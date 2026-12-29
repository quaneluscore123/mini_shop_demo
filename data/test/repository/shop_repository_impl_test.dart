import 'dart:convert';
import 'dart:typed_data';

import 'package:data/data.dart';
import 'package:dio/dio.dart';
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAdapter implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  final bodies = <String>[];
  int statusCode = 200;
  Object response = <String, dynamic>{};
  DioException? error;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (requestStream != null) {
      bodies.add(utf8.decode((await requestStream.toList()).expand((bytes) => bytes).toList()));
    }
    if (error != null) {
      throw DioException(requestOptions: options, type: error!.type);
    }

    return ResponseBody.fromString(
      json.encode(response),
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

const _kiwi = Product(id: 30, title: 'Kiwi', priceInCents: 249, thumbnail: 'https://a/kiwi.webp');
const _apple = Product(id: 16, title: 'Apple', priceInCents: 199, thumbnail: 'https://a/apple.webp');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _FakeAdapter adapter;
  late SharedPreferences preferences;
  late ShopRepository repository;

  ShopRepository createRepository(DummyJsonApiClient client) => ShopRepositoryImpl(
        ShopApiService(client),
        CartPreferences(preferences),
        ApiProductDataMapper(),
        PreferenceCartItemDataMapper(),
      );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();
    adapter = _FakeAdapter();
    final client = DummyJsonApiClient();
    client.dio
      // The connectivity check needs a real device.
      ..interceptors.removeWhere((interceptor) => interceptor is ConnectivityInterceptor)
      ..httpClientAdapter = adapter;
    repository = createRepository(client);
  });

  test('requests are never retried automatically', () {
    final interceptors = DummyJsonApiClient().dio.interceptors;

    expect(interceptors.whereType<RetryOnErrorInterceptor>(), isEmpty);
    expect(interceptors.whereType<ConnectivityInterceptor>(), isNotEmpty);
  });

  group('getProducts', () {
    test('loads the catalog and converts prices to cents', () async {
      adapter.response = {
        'products': [
          {'id': 1, 'title': 'Mascara', 'price': 9.99, 'thumbnail': 'https://a/1.webp', 'stock': 5},
          {'id': 2, 'title': 'Sofa', 'price': 2500, 'thumbnail': 'https://a/2.webp'},
        ],
        'total': 194,
        'skip': 12,
        'limit': 12,
      };

      final result = await repository.getProducts(query: '', limit: 12, skip: 12);

      expect(
        adapter.requests.single.uri.toString(),
        'https://dummyjson.com/products?limit=12&skip=12',
      );
      expect(result.total, 194);
      expect(result.data, const [
        Product(id: 1, title: 'Mascara', priceInCents: 999, thumbnail: 'https://a/1.webp'),
        Product(id: 2, title: 'Sofa', priceInCents: 250000, thumbnail: 'https://a/2.webp'),
      ]);
    });

    test('searches with an encoded keyword', () async {
      adapter.response = {'products': <Object>[], 'total': 0, 'skip': 0, 'limit': 0};

      final result = await repository.getProducts(query: 'táo & kiwi', limit: 12, skip: 0);

      final uri = adapter.requests.single.uri;
      expect(uri.path, '/products/search');
      expect(uri.query, isNot(contains(' ')));
      expect(uri.queryParameters, {'q': 'táo & kiwi', 'limit': '12', 'skip': '0'});
      expect(result.data, isEmpty);
      expect(result.total, 0);
    });

    final validProduct = {'id': 1, 'title': 'Mascara', 'price': 9.99};
    final invalidResponses = <String, Object>{
      'the response is not an object': <Object>[],
      'products is missing': {'total': 1},
      'products has the wrong type': {'products': 'none', 'total': 1},
      for (final key in validProduct.keys)
        'a product has no $key': {
          'products': [
            {...validProduct}..remove(key),
          ],
          'total': 1,
        },
      'a price is a text': {
        'products': [
          {...validProduct, 'price': '9.99'},
        ],
        'total': 1,
      },
    };
    invalidResponses.forEach((description, response) {
      test('reports a decode error when $description', () async {
        adapter.response = response;

        await expectLater(
          repository.getProducts(query: '', limit: 12, skip: 0),
          throwsA(
            isA<RemoteException>()
                .having((e) => e.kind, 'kind', RemoteExceptionKind.decodeError),
          ),
        );
      });
    });

    test('accepts a product without a picture', () async {
      adapter.response = {
        'products': [validProduct],
        'total': 1,
      };

      final result = await repository.getProducts(query: '', limit: 12, skip: 0);

      expect(result.data.single.thumbnail, isEmpty);
    });
  });

  group('submitCart', () {
    const items = [CartItem(product: _apple, quantity: 2), CartItem(product: _kiwi)];

    test('posts ids and quantities as JSON and reads the receipt', () async {
      adapter
        ..statusCode = 201
        ..response = {'id': 209, 'totalQuantity': 3, 'products': <Object>[]};

      final receipt = await repository.submitCart(items);

      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.uri.toString(), 'https://dummyjson.com/carts/add');
      expect(request.contentType, startsWith('application/json'));
      expect(json.decode(adapter.bodies.single), {
        'userId': 1,
        'products': [
          {'id': 16, 'quantity': 2},
          {'id': 30, 'quantity': 1},
        ],
      });
      expect(receipt, const CartReceipt(id: 209, totalQuantity: 3));
    });

    test('sends only one request when the connection fails', () async {
      adapter.error = DioException(
        requestOptions: RequestOptions(),
        type: DioExceptionType.receiveTimeout,
      );

      await expectLater(repository.submitCart(items), throwsA(isA<RemoteException>()));
      expect(adapter.requests, hasLength(1));
    });

    test('fails on a server error', () async {
      adapter.statusCode = 500;

      await expectLater(repository.submitCart(items), throwsA(isA<RemoteException>()));
    });
  });

  group('local cart', () {
    test('restores quantity, picture, title and price after a restart', () async {
      const items = [CartItem(product: _apple, quantity: 2), CartItem(product: _kiwi)];

      await repository.saveLocalCart(items);

      expect(createRepository(DummyJsonApiClient()).getLocalCart(), items);
    });

    test('is removed from the device when it is empty', () async {
      await repository.saveLocalCart(const [CartItem(product: _apple)]);
      await repository.saveLocalCart(const []);

      expect(preferences.getKeys(), isEmpty);
      expect(repository.getLocalCart(), isEmpty);
    });

    test('is empty when the saved data can not be read', () async {
      await preferences.setString(SharedPreferenceKeys.cart, '{broken');

      expect(repository.getLocalCart(), isEmpty);
    });
  });
}
