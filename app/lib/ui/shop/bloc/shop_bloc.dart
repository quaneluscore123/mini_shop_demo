import 'dart:async';

import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

import '../../../app.dart';
import 'shop.dart';

@Injectable()
class ShopBloc extends BaseBloc<ShopEvent, ShopState> {
  ShopBloc(this._getProductsUseCase) : super(const ShopState()) {
    on<ShopInitiated>(
      (event, emit) => _loadFirstPage(query: '', emit: emit),
      transformer: log(),
    );

    // A new keyword cancels both the pending delay and the running search of the previous one.
    on<ShopSearchChanged>(
      _onSearchChanged,
      transformer: switchMap(),
    );

    on<ShopFirstPageRetried>(
      (event, emit) => _loadFirstPage(query: state.query, emit: emit),
      transformer: exhaustMap(),
    );

    on<ShopNextPageRequested>(
      _onNextPageRequested,
      transformer: log(),
    );
  }

  static const _limit = PagingConstants.productsPerPage;

  final GetProductsUseCase _getProductsUseCase;

  /// Grows with every first page request, so late answers of older requests can be recognized.
  int _generation = 0;

  Future<void> _onSearchChanged(ShopSearchChanged event, Emitter<ShopState> emit) async {
    if (!event.isImmediate) {
      await Future<void>.delayed(DurationConstants.searchDebounceDuration);
      if (emit.isDone) {
        return;
      }
    }

    final query = event.query.trim();
    if (query == state.query && state.status == ShopStatus.success) {
      return;
    }

    await _loadFirstPage(query: query, emit: emit);
  }

  Future<void> _loadFirstPage({
    required String query,
    required Emitter<ShopState> emit,
  }) {
    final generation = ++_generation;

    return runBlocCatching(
      doOnSubscribe: () async => emit(ShopState(query: query)),
      action: () async {
        final output = await _getProductsUseCase.execute(
          GetProductsInput(query: query, limit: _limit, skip: 0),
        );
        if (generation == _generation) {
          emit(_appendPage(output).copyWith(status: ShopStatus.success));
        }
      },
      doOnError: (_) async {
        if (generation == _generation) {
          emit(state.copyWith(status: ShopStatus.failure));
        }
      },
      handleLoading: false,
      handleError: false,
    );
  }

  Future<void> _onNextPageRequested(ShopNextPageRequested event, Emitter<ShopState> emit) async {
    final canLoad = state.status == ShopStatus.success &&
        state.hasMore &&
        !state.isLoadingMore &&
        (event.isRetry || !state.isLoadMoreFailed);
    if (!canLoad) {
      return;
    }

    final generation = _generation;
    await runBlocCatching(
      doOnSubscribe: () async => emit(
        state.copyWith(isLoadingMore: true, isLoadMoreFailed: false),
      ),
      action: () async {
        final output = await _getProductsUseCase.execute(
          GetProductsInput(query: state.query, limit: _limit, skip: state.nextSkip),
        );
        if (generation == _generation) {
          emit(_appendPage(output).copyWith(isLoadingMore: false));
        }
      },
      doOnError: (_) async {
        if (generation == _generation) {
          emit(state.copyWith(isLoadingMore: false, isLoadMoreFailed: true));
        }
      },
      handleLoading: false,
      handleError: false,
    );
  }

  ShopState _appendPage(GetProductsOutput page) {
    final knownIds = state.products.map((product) => product.id).toSet();
    final nextSkip = state.nextSkip + _limit;

    return state.copyWith(
      products: [
        ...state.products,
        ...page.products.where((product) => knownIds.add(product.id)),
      ],
      nextSkip: nextSkip,
      // An empty page also ends the list, otherwise a wrong total would load forever.
      hasMore: page.products.isNotEmpty && nextSkip < page.total,
    );
  }
}
