import 'dart:async';

import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../app.dart';
import 'cart.dart';

/// Lives as long as the app, so that every screen shares the same cart.
@LazySingleton()
class CartBloc extends BaseBloc<CartEvent, CartState> {
  CartBloc(
    this._getLocalCartUseCase,
    this._saveLocalCartUseCase,
    this._submitCartUseCase,
  ) : super(const CartState()) {
    on<CartRestored>(_onRestored, transformer: log());
    on<CartProductAdded>(_onProductAdded, transformer: log());
    on<CartItemDecreased>(_onItemDecreased, transformer: log());
    on<CartItemRemoved>(_onItemRemoved, transformer: log());
    on<CartSubmitted>(_onSubmitted, transformer: log());
    on<CartReceiptDismissed>(_onReceiptDismissed, transformer: log());
  }

  final GetLocalCartUseCase _getLocalCartUseCase;
  final SaveLocalCartUseCase _saveLocalCartUseCase;
  final SubmitCartUseCase _submitCartUseCase;

  Future<void> _lastSave = Future.value();

  Future<void> _onRestored(CartRestored event, Emitter<CartState> emit) {
    return runBlocCatching(
      action: () async {
        final output = _getLocalCartUseCase.execute(const GetLocalCartInput());
        emit(state.copyWith(items: output.items));
      },
      handleLoading: false,
      handleError: false,
    );
  }

  Future<void> _onProductAdded(CartProductAdded event, Emitter<CartState> emit) {
    final id = event.product.id;
    final isInCart = state.items.any((item) => item.product.id == id);

    return _changeItems(
      emit,
      isInCart
          ? _withQuantityChange(id, 1)
          : [...state.items, CartItem(product: event.product)],
    );
  }

  Future<void> _onItemDecreased(CartItemDecreased event, Emitter<CartState> emit) {
    return _changeItems(emit, _withQuantityChange(event.productId, -1));
  }

  Future<void> _onItemRemoved(CartItemRemoved event, Emitter<CartState> emit) {
    return _changeItems(
      emit,
      state.items.where((item) => item.product.id != event.productId).toList(),
    );
  }

  Future<void> _onSubmitted(CartSubmitted event, Emitter<CartState> emit) async {
    if (state.isSubmitting || state.items.isEmpty) {
      return;
    }

    await runBlocCatching(
      doOnSubscribe: () async => emit(
        state.copyWith(submitStatus: CartSubmitStatus.submitting),
      ),
      action: () async {
        final output = await _submitCartUseCase.execute(SubmitCartInput(items: state.items));
        emit(CartState(receipt: output.receipt));
        await _save(const []);
      },
      doOnError: (_) async => emit(
        state.copyWith(submitStatus: CartSubmitStatus.failure),
      ),
      handleLoading: false,
      handleError: false,
    );
  }

  void _onReceiptDismissed(CartReceiptDismissed event, Emitter<CartState> emit) {
    emit(state.copyWith(receipt: null));
  }

  List<CartItem> _withQuantityChange(int productId, int change) {
    return [
      for (final item in state.items)
        if (item.product.id == productId && item.quantity + change >= 1)
          item.copyWith(quantity: item.quantity + change)
        else
          item,
    ];
  }

  Future<void> _changeItems(Emitter<CartState> emit, List<CartItem> items) async {
    if (state.isSubmitting) {
      return;
    }

    // Also drops the receipt or the error of the previous submit.
    emit(CartState(items: items));
    await _save(items);
  }

  /// Saves one after the other, so that the latest cart always wins. A failed save keeps the cart
  /// in memory, and the next change saves everything again.
  Future<void> _save(List<CartItem> items) {
    return _lastSave = _lastSave.then(
      (_) => runBlocCatching(
        action: () async {
          await _saveLocalCartUseCase.execute(SaveLocalCartInput(items: items));
        },
        handleLoading: false,
        handleError: false,
      ),
    );
  }
}
