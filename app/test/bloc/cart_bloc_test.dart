// ignore_for_file: missing_run_bloc_catching
import 'dart:async';

import 'package:app/ui/cart/bloc/cart.dart';
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class MockGetLocalCartUseCase extends Mock implements GetLocalCartUseCase {}

class MockSaveLocalCartUseCase extends Mock implements SaveLocalCartUseCase {}

class MockSubmitCartUseCase extends Mock implements SubmitCartUseCase {}

const _apple = Product(id: 1, title: 'Apple', priceInCents: 199);
const _kiwi = Product(id: 2, title: 'Kiwi', priceInCents: 249);
const _items = [CartItem(product: _apple, quantity: 2), CartItem(product: _kiwi)];
const _receipt = CartReceipt(id: 51, totalQuantity: 3);

void main() {
  late MockGetLocalCartUseCase getLocalCart;
  late MockSaveLocalCartUseCase saveLocalCart;
  late MockSubmitCartUseCase submitCart;
  late CartBloc bloc;
  late List<List<CartItem>> saved;

  Future<void> settle() => pumpEventQueue();

  Future<void> restore([List<CartItem> items = _items]) async {
    when(() => getLocalCart.execute(const GetLocalCartInput()))
        .thenReturn(GetLocalCartOutput(items: items));
    bloc.add(const CartRestored());
    await settle();
  }

  setUpAll(() {
    registerFallbackValue(const SaveLocalCartInput(items: []));
    registerFallbackValue(const SubmitCartInput(items: []));
  });

  setUp(() {
    getLocalCart = MockGetLocalCartUseCase();
    saveLocalCart = MockSaveLocalCartUseCase();
    submitCart = MockSubmitCartUseCase();
    saved = [];
    when(() => saveLocalCart.execute(any())).thenAnswer((invocation) async {
      saved.add((invocation.positionalArguments.single as SaveLocalCartInput).items);

      return const SaveLocalCartOutput();
    });
    bloc = CartBloc(getLocalCart, saveLocalCart, submitCart);
  });

  tearDown(() => bloc.close());

  test('restores the saved cart', () async {
    await restore();

    expect(bloc.state.items, _items);
    expect(bloc.state.totalQuantity, 3);
    expect(bloc.state.subtotalInCents, 647);
  });

  test('adding the same product twice makes one line of two', () async {
    bloc
      ..add(const CartProductAdded(product: _apple))
      ..add(const CartProductAdded(product: _apple));
    await settle();

    expect(bloc.state.items, const [CartItem(product: _apple, quantity: 2)]);
    expect(bloc.state.items.single.totalInCents, 398);
  });

  test('decreases down to one, removes, and saves every change', () async {
    await restore();

    bloc
      ..add(const CartItemDecreased(productId: 1))
      ..add(const CartItemDecreased(productId: 1))
      ..add(const CartItemRemoved(productId: 2));
    await settle();

    expect(bloc.state.items, const [CartItem(product: _apple)]);
    expect(saved.first, const [CartItem(product: _apple), CartItem(product: _kiwi)]);
    expect(saved.last, bloc.state.items);
  });

  test('a failed save keeps the cart and does not block the next save', () async {
    when(() => saveLocalCart.execute(any())).thenThrow(AppUncaughtException(Exception()));
    bloc.add(const CartProductAdded(product: _apple));
    await settle();
    expect(bloc.state.totalQuantity, 1);

    when(() => saveLocalCart.execute(any())).thenAnswer((invocation) async {
      saved.add((invocation.positionalArguments.single as SaveLocalCartInput).items);

      return const SaveLocalCartOutput();
    });
    bloc.add(const CartProductAdded(product: _apple));
    await settle();
    expect(saved.single.single.quantity, 2);
  });

  group('submit', () {
    test('does nothing for an empty cart', () async {
      bloc.add(const CartSubmitted());
      await settle();

      verifyNever(() => submitCart.execute(any()));
    });

    test('blocks edits and a second submit while waiting', () async {
      final response = Completer<SubmitCartOutput>();
      when(() => submitCart.execute(any())).thenAnswer((_) => response.future);
      await restore();

      bloc
        ..add(const CartSubmitted())
        ..add(const CartSubmitted())
        ..add(const CartProductAdded(product: _kiwi))
        ..add(const CartItemDecreased(productId: 1))
        ..add(const CartItemRemoved(productId: 1));
      await settle();

      expect(bloc.state.isSubmitting, true);
      expect(bloc.state.items, _items);
      expect(saved, isEmpty);
      verify(() => submitCart.execute(const SubmitCartInput(items: _items))).called(1);
      response.complete(const SubmitCartOutput(receipt: _receipt));
      await settle();
    });

    test('success shows the receipt and clears memory and device', () async {
      when(() => submitCart.execute(any()))
          .thenAnswer((_) async => const SubmitCartOutput(receipt: _receipt));
      await restore();

      bloc.add(const CartSubmitted());
      await settle();
      expect(bloc.state, const CartState(receipt: _receipt));
      expect(saved, [isEmpty]);

      bloc.add(const CartReceiptDismissed());
      await settle();
      expect(bloc.state, const CartState());
    });

    test('failure keeps the cart and can be retried', () async {
      when(() => submitCart.execute(any()))
          .thenThrow(const RemoteException(kind: RemoteExceptionKind.network));
      await restore();
      bloc.add(const CartSubmitted());
      await settle();
      expect(bloc.state.submitStatus, CartSubmitStatus.failure);
      expect(bloc.state.items, _items);
      expect(saved, isEmpty);

      when(() => submitCart.execute(any()))
          .thenAnswer((_) async => const SubmitCartOutput(receipt: _receipt));
      bloc.add(const CartSubmitted());
      await settle();
      expect(bloc.state.receipt, _receipt);
    });
  });
}
