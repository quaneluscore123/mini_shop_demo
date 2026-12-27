// ignore_for_file: missing_run_bloc_catching
import 'dart:async';

import 'package:app/ui/shop/bloc/shop.dart';
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class MockGetProductsUseCase extends Mock implements GetProductsUseCase {}

GetProductsInput _input({int skip = 0, String query = ''}) =>
    GetProductsInput(limit: 12, skip: skip, query: query);

GetProductsOutput _page(int from, int to, {required int total}) => GetProductsOutput(
      products: [for (var id = from; id <= to; id++) Product(id: id, title: 'Product $id')],
      total: total,
    );

void main() {
  late MockGetProductsUseCase useCase;
  late ShopBloc bloc;

  const typingDelay = Duration(milliseconds: 400);
  const error = RemoteException(kind: RemoteExceptionKind.network);

  Future<void> settle() => pumpEventQueue();
  List<int> ids() => bloc.state.products.map((product) => product.id).toList();
  List<int> range(int from, int to) => [for (var id = from; id <= to; id++) id];

  setUpAll(() => registerFallbackValue(_input()));

  setUp(() {
    useCase = MockGetProductsUseCase();
    bloc = ShopBloc(useCase);
    when(() => useCase.execute(_input())).thenAnswer((_) async => _page(1, 12, total: 30));
  });

  tearDown(() => bloc.close());

  group('paging', () {
    test('loads pages with skip 0, 12, 24 and stops at the total', () async {
      when(() => useCase.execute(_input(skip: 12)))
          .thenAnswer((_) async => _page(13, 24, total: 30));
      when(() => useCase.execute(_input(skip: 24)))
          .thenAnswer((_) async => _page(25, 30, total: 30));

      bloc.add(const ShopInitiated());
      await settle();
      expect(ids(), range(1, 12));
      expect(bloc.state.hasMore, true);

      bloc.add(const ShopNextPageRequested());
      await settle();
      bloc.add(const ShopNextPageRequested());
      await settle();
      expect(ids(), range(1, 30));
      expect(bloc.state.hasMore, false);

      bloc.add(const ShopNextPageRequested());
      await settle();
      verify(() => useCase.execute(any())).called(3);
    });

    test('requests a page only once while it is loading', () async {
      final page = Completer<GetProductsOutput>();
      when(() => useCase.execute(_input(skip: 12))).thenAnswer((_) => page.future);
      bloc.add(const ShopInitiated());
      await settle();

      bloc
        ..add(const ShopNextPageRequested())
        ..add(const ShopNextPageRequested())
        ..add(const ShopNextPageRequested());
      await settle();
      expect(bloc.state.isLoadingMore, true);
      page.complete(_page(13, 24, total: 30));
      await settle();

      verify(() => useCase.execute(_input(skip: 12))).called(1);
      expect(ids(), range(1, 24));
    });

    test('drops duplicates without shifting the next page', () async {
      when(() => useCase.execute(_input(skip: 12)))
          .thenAnswer((_) async => _page(11, 22, total: 30));
      bloc.add(const ShopInitiated());
      await settle();
      bloc.add(const ShopNextPageRequested());
      await settle();

      expect(ids(), range(1, 22));
      expect(bloc.state.nextSkip, 24);
    });

    test('keeps the products after a failure and retries the same page', () async {
      when(() => useCase.execute(_input(skip: 12))).thenThrow(error);
      bloc.add(const ShopInitiated());
      await settle();
      bloc.add(const ShopNextPageRequested());
      await settle();
      expect(ids(), range(1, 12));
      expect(bloc.state.isLoadMoreFailed, true);

      // Scrolling must not hammer a failing server.
      bloc.add(const ShopNextPageRequested());
      await settle();
      verify(() => useCase.execute(_input(skip: 12))).called(1);

      when(() => useCase.execute(_input(skip: 12)))
          .thenAnswer((_) async => _page(13, 24, total: 30));
      bloc.add(const ShopNextPageRequested(isRetry: true));
      await settle();
      verify(() => useCase.execute(_input(skip: 12))).called(1);
      expect(ids(), range(1, 24));
      expect(bloc.state.isLoadMoreFailed, false);
    });

    test('shows an error for the first page and can retry', () async {
      when(() => useCase.execute(_input())).thenThrow(error);
      bloc.add(const ShopInitiated());
      await settle();
      expect(bloc.state.status, ShopStatus.failure);

      when(() => useCase.execute(_input())).thenAnswer((_) async => _page(1, 12, total: 30));
      bloc.add(const ShopFirstPageRetried());
      await settle();
      expect(bloc.state.status, ShopStatus.success);
      expect(ids(), range(1, 12));
    });
  });

  group('search', () {
    test('waits 400 ms after the last key and searches once', () async {
      when(() => useCase.execute(_input(query: 'phone')))
          .thenAnswer((_) async => _page(101, 112, total: 23));
      bloc.add(const ShopInitiated());
      await settle();

      bloc.add(const ShopSearchChanged(query: 'pho'));
      await Future<void>.delayed(typingDelay ~/ 2);
      bloc.add(const ShopSearchChanged(query: 'phone'));
      await Future<void>.delayed(typingDelay * 0.75);
      verifyNever(() => useCase.execute(_input(query: 'phone')));
      await Future<void>.delayed(typingDelay ~/ 2);

      verify(() => useCase.execute(_input(query: 'phone'))).called(1);
      verifyNever(() => useCase.execute(_input(query: 'pho')));
      expect(ids(), range(101, 112));
      expect(bloc.state.nextSkip, 12);
    });

    test('pages through the search result with its own skip', () async {
      when(() => useCase.execute(_input(skip: 12)))
          .thenAnswer((_) async => _page(13, 24, total: 30));
      when(() => useCase.execute(_input(query: 'phone')))
          .thenAnswer((_) async => _page(101, 112, total: 23));
      when(() => useCase.execute(_input(query: 'phone', skip: 12)))
          .thenAnswer((_) async => _page(113, 123, total: 23));
      bloc.add(const ShopInitiated());
      await settle();
      bloc.add(const ShopNextPageRequested());
      await settle();

      bloc.add(const ShopSearchChanged(query: 'phone', isImmediate: true));
      await settle();
      bloc.add(const ShopNextPageRequested());
      await settle();

      expect(ids(), range(101, 123));
      expect(bloc.state.hasMore, false);
    });

    test('ignores late answers of the previous keyword', () async {
      final slowSearch = Completer<GetProductsOutput>();
      final slowPage = Completer<GetProductsOutput>();
      when(() => useCase.execute(_input(skip: 12))).thenAnswer((_) => slowPage.future);
      when(() => useCase.execute(_input(query: 'slow'))).thenAnswer((_) => slowSearch.future);
      when(() => useCase.execute(_input(query: 'fast')))
          .thenAnswer((_) async => _page(201, 203, total: 3));
      bloc.add(const ShopInitiated());
      await settle();
      bloc.add(const ShopNextPageRequested());
      await settle();
      bloc.add(const ShopSearchChanged(query: 'slow', isImmediate: true));
      await settle();
      bloc.add(const ShopSearchChanged(query: 'fast', isImmediate: true));
      await settle();

      slowPage.complete(_page(13, 24, total: 30));
      slowSearch.complete(_page(301, 312, total: 50));
      await settle();

      expect(bloc.state.query, 'fast');
      expect(ids(), range(201, 203));
      expect(bloc.state.isLoadingMore, false);
    });

    test('clearing the keyword cancels the typed one and shows the catalog', () async {
      when(() => useCase.execute(_input(query: 'kiwii')))
          .thenAnswer((_) async => const GetProductsOutput());
      bloc.add(const ShopSearchChanged(query: 'kiwii', isImmediate: true));
      await settle();
      expect(bloc.state.isEmpty, true);

      bloc
        ..add(const ShopSearchChanged(query: 'kiwiii'))
        ..add(const ShopSearchChanged(query: '', isImmediate: true));
      await Future<void>.delayed(typingDelay * 1.25);

      expect(bloc.state.query, '');
      expect(ids(), range(1, 12));
      verifyNever(() => useCase.execute(_input(query: 'kiwiii')));
    });
  });
}
