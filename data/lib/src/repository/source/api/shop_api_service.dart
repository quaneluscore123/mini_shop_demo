import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../data.dart';

@LazySingleton()
class ShopApiService {
  ShopApiService(this._client);

  final DummyJsonApiClient _client;

  static const _userId = 1;

  Future<ApiProductPageData> getProducts({
    required int limit,
    required int skip,
  }) {
    return _client.requestObject(
      method: RestMethod.get,
      path: '/products',
      queryParameters: {'limit': limit, 'skip': skip},
      fromJson: ApiProductPageData.fromJson,
    );
  }

  Future<ApiProductPageData> searchProducts({
    required String query,
    required int limit,
    required int skip,
  }) {
    return _client.requestObject(
      method: RestMethod.get,
      path: '/products/search',
      queryParameters: {'q': query, 'limit': limit, 'skip': skip},
      fromJson: ApiProductPageData.fromJson,
    );
  }

  Future<ApiCartReceiptData> addCart(Map<int, int> quantities) {
    return _client.requestObject(
      method: RestMethod.post,
      path: '/carts/add',
      body: {
        'userId': _userId,
        'products': [
          for (final entry in quantities.entries) {'id': entry.key, 'quantity': entry.value},
        ],
      },
      options: Options(contentType: Headers.jsonContentType),
      fromJson: ApiCartReceiptData.fromJson,
    );
  }
}
