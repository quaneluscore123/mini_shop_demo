import 'dart:async';
import 'dart:io';

import 'package:app/app.dart';
import 'package:app/ui/cart/bloc/cart.dart';
import 'package:app/ui/shop/bloc/shop.dart';
import 'package:app/ui/shop/widget/product_card.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:resources/resources.dart';
import 'package:shared/shared.dart';

/// Set it to a folder to save a picture of each state there.
const _screenshotFolder = String.fromEnvironment('SCREENSHOTS');

class MockShopRepository extends Mock implements ShopRepository {}

class MockAppNavigator extends Mock implements AppNavigator {}

class MockAppBloc extends Mock implements AppBloc {}

const _names = ['Apple', 'Kiwi', 'Lemon', 'Strawberry'];
const _prices = [199, 249, 99, 399];

// Without a thumbnail the bundled fruits are shown.
Product _product(int id) => Product(
      id: id,
      title: _names[(id - 1) % 4],
      priceInCents: _prices[(id - 1) % 4],
    );

void main() {
  late MockShopRepository repository;
  late MockAppNavigator navigator;
  late CartBloc cartBloc;
  late List<CartItem> savedCart;

  const error = RemoteException(kind: RemoteExceptionKind.network);
  final cart = [CartItem(product: _product(1), quantity: 2), CartItem(product: _product(2))];

  setUpAll(() async {
    registerFallbackValue(const AppRouteInfo.cart());
    if (_screenshotFolder.isNotEmpty) {
      final fonts = '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
      Future<ByteData> read(String name) async =>
          ByteData.sublistView(await File('$fonts/$name').readAsBytes());
      await (FontLoader('MaterialIcons')..addFont(read('MaterialIcons-Regular.otf'))).load();
      final roboto = FontLoader('Roboto');
      for (final weight in ['Regular', 'Medium', 'Bold']) {
        roboto.addFont(read('Roboto-$weight.ttf'));
      }
      await roboto.load();
    }
  });

  setUp(() {
    repository = MockShopRepository();
    navigator = MockAppNavigator();
    savedCart = [];
    when(() => repository.getLocalCart()).thenAnswer((_) => savedCart);
    when(() => repository.saveLocalCart(any())).thenAnswer((invocation) async {
      savedCart = invocation.positionalArguments.single as List<CartItem>;
    });
    when(
      () => repository.getProducts(
        query: any(named: 'query'),
        limit: any(named: 'limit'),
        skip: any(named: 'skip'),
      ),
    ).thenAnswer((invocation) async {
      final skip = invocation.namedArguments[#skip] as int;

      return invocation.namedArguments[#query] == 'kiwii'
          ? const PagedList(data: [], total: 0)
          : PagedList(data: [for (var i = 1; i <= 12; i++) _product(skip + i)], total: 36);
    });
    GetIt.instance
      ..registerSingleton<AppNavigator>(navigator)
      ..registerSingleton<AppBloc>(MockAppBloc())
      ..registerFactory<CommonBloc>(() => CommonBloc(ClearCurrentUserDataUseCaseFake()))
      ..registerFactory<ShopBloc>(() => ShopBloc(GetProductsUseCase(repository)));
  });

  tearDown(() => GetIt.instance.reset());

  Future<void> pumpPage(WidgetTester tester, Widget page) async {
    // Created here and not in setUp, because it has to use the fake clock of the test.
    cartBloc = CartBloc(
      GetLocalCartUseCase(repository),
      SaveLocalCartUseCase(repository),
      SubmitCartUseCase(repository),
    );
    tester.view
      ..physicalSize = const Size(780, 1688)
      ..devicePixelRatio = 2
      ..padding = const FakeViewPadding(top: 94, bottom: 68);
    addTearDown(tester.view.reset);
    final key = GlobalKey<NavigatorState>();
    when(() => navigator.push<Object?>(any())).thenAnswer(
      (_) => key.currentState!.push<Object?>(
        MaterialPageRoute<Object?>(builder: (_) => const CartPage()),
      ),
    );
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(
          DeviceConstants.designDeviceWidth,
          DeviceConstants.designDeviceHeight,
        ),
        builder: (_, __) => MaterialApp(
          navigatorKey: key,
          debugShowCheckedModeBanner: false,
          locale: const Locale('vi'),
          supportedLocales: S.delegate.supportedLocales,
          localizationsDelegates: const [
            S.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          builder: (_, child) => BlocProvider.value(value: cartBloc, child: child!),
          home: page,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  }

  Future<void> restoreCart(WidgetTester tester) async {
    savedCart = cart;
    cartBloc.add(const CartRestored());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  }

  Future<void> screenshot(WidgetTester tester, String name) async {
    if (_screenshotFolder.isEmpty) {
      return;
    }
    await tester.runAsync(() async {
      for (final element in find.byType(Image).evaluate()) {
        await precacheImage((element.widget as Image).image, element);
      }
    });
    await tester.pump(const Duration(milliseconds: 100));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile(Uri.file('$_screenshotFolder/$name.png', windows: Platform.isWindows)),
    );
  }

  IconButton button(WidgetTester tester, Finder icon) => tester.widget<IconButton>(
        find.ancestor(of: icon, matching: find.byType(IconButton)).first,
      );

  Finder badge(String text) => find.descendant(of: find.byType(Badge), matching: find.text(text));

  group('shop', () {
    testWidgets('adds to the badge and loads more near the end', (tester) async {
      await pumpPage(tester, const ShopPage());
      expect(find.byType(ProductCard), findsWidgets);
      expect(find.text(r'$1.99'), findsWidgets);

      await tester.tap(find.byTooltip('Thêm Apple vào giỏ').first);
      await tester.tap(find.byTooltip('Thêm Apple vào giỏ').first);
      await tester.tap(find.byTooltip('Thêm Kiwi vào giỏ').first);
      await tester.pumpAndSettle();
      expect(badge('3'), findsOneWidget);
      expect(savedCart, cart);

      final nextPage = Completer<PagedList<Product>>();
      when(() => repository.getProducts(query: '', limit: 12, skip: 12))
          .thenAnswer((_) => nextPage.future);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -3000));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Đang tải thêm...'), findsOneWidget);
      await screenshot(tester, '01');

      nextPage.completeError(error);
      await tester.pumpAndSettle();
      expect(find.text('Chưa tải thêm được sản phẩm.'), findsOneWidget);
      when(() => repository.getProducts(query: '', limit: 12, skip: 12)).thenAnswer(
        (_) async => PagedList(data: [for (var i = 13; i <= 24; i++) _product(i)], total: 24),
      );
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(find.text('Chưa tải thêm được sản phẩm.'), findsNothing);
      verify(() => repository.getProducts(query: '', limit: 12, skip: 12)).called(2);
    });

    testWidgets('shows the empty search and returns to the catalog', (tester) async {
      await pumpPage(tester, const ShopPage());
      await restoreCart(tester);
      await screenshot(tester, '01-top');
      await tester.enterText(find.byType(TextField), 'kiwii');
      await tester.pump(const Duration(milliseconds: 450));
      await tester.pumpAndSettle();
      expect(find.text('Không tìm thấy sản phẩm'), findsOneWidget);
      await screenshot(tester, '04');

      await tester.tap(find.text('Xóa tìm kiếm'));
      await tester.pumpAndSettle();
      expect(find.text('kiwii'), findsNothing);
      expect(find.byType(ProductCard), findsWidgets);
    });

    testWidgets('shows an error for the first page and retries', (tester) async {
      when(() => repository.getProducts(query: '', limit: 12, skip: 0)).thenThrow(error);
      await pumpPage(tester, const ShopPage());
      expect(find.text('Chưa tải được sản phẩm'), findsOneWidget);
      await screenshot(tester, '07-first-page-error');

      when(() => repository.getProducts(query: '', limit: 12, skip: 0)).thenAnswer(
        (_) async => PagedList(data: [for (var i = 1; i <= 12; i++) _product(i)], total: 12),
      );
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(find.byType(ProductCard), findsWidgets);
    });

    testWidgets('keeps the keyword and the position while the cart is open', (tester) async {
      await pumpPage(tester, const ShopPage());
      await tester.enterText(find.byType(TextField), 'fruit');
      await tester.pump(const Duration(milliseconds: 450));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
      await tester.pumpAndSettle();
      final scrollable = find.descendant(
        of: find.byType(CustomScrollView),
        matching: find.byType(Scrollable),
      );
      final position = tester.state<ScrollableState>(scrollable).position.pixels;
      expect(position, greaterThan(300));

      await tester.tap(find.byTooltip('Giỏ hàng'));
      await tester.pumpAndSettle();
      expect(find.text('Giỏ hàng đang trống'), findsOneWidget);
      await tester.tap(find.text('Xem sản phẩm'));
      await tester.pumpAndSettle();

      expect(find.text('fruit'), findsOneWidget);
      expect(tester.state<ScrollableState>(scrollable).position.pixels, position);
      verify(() => repository.getProducts(query: 'fruit', limit: 12, skip: 0)).called(1);
    });
  });

  group('press effect', () {
    Future<void> expectSinks(WidgetTester tester, Finder target, double shadowY) async {
      final box = find.descendant(
        of: find.ancestor(of: target, matching: find.byType(PressableShadow)).first,
        matching: find.byType(DecoratedBox),
      );
      double shadow() {
        final decoration = tester.widget<DecoratedBox>(box.first).decoration as BoxDecoration;

        return decoration.boxShadow!.single.offset.dy;
      }

      final top = tester.getTopLeft(target).dy;
      expect(shadow(), shadowY);

      final gesture = await tester.startGesture(tester.getCenter(target));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(shadow(), 0);
      expect(tester.getTopLeft(target).dy - top, moreOrLessEquals(shadowY, epsilon: 0.01));

      await gesture.moveBy(const Offset(0, -40));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(shadow(), shadowY);
      await gesture.cancel();
      await tester.pumpAndSettle();
    }

    testWidgets('sinks a circle by 2', (tester) async {
      await pumpPage(tester, const ShopPage());
      await expectSinks(tester, find.byIcon(Icons.add).first, Dimens.d2.responsive());
      await expectSinks(
        tester,
        find.byIcon(Icons.shopping_bag_outlined),
        Dimens.d2.responsive(),
      );
    });

    testWidgets('sinks other buttons by 4', (tester) async {
      await pumpPage(tester, const CartPage());
      await restoreCart(tester);
      await expectSinks(tester, find.text('Gửi giỏ hàng'), Dimens.d4.responsive());
    });
  });

  group('cart', () {
    testWidgets('shows totals, locks minus at one, edits and empties', (tester) async {
      await pumpPage(tester, const CartPage());
      await restoreCart(tester);
      expect(find.text(r'$3.98'), findsOneWidget);
      expect(find.text(r'$6.47'), findsOneWidget);
      expect(find.text('Tạm tính (3 sản phẩm)'), findsOneWidget);
      expect(button(tester, find.byIcon(Icons.remove).first).onPressed, isNotNull);
      expect(button(tester, find.byIcon(Icons.remove).last).onPressed, isNull);
      await screenshot(tester, '02');

      await tester.tap(find.byIcon(Icons.add).last);
      await tester.pumpAndSettle();
      expect(find.text(r'$8.96'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.remove).first);
      await tester.pumpAndSettle();
      expect(find.text(r'$6.97'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.delete_outline).first);
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.delete_outline).first);
      await tester.pumpAndSettle();
      expect(find.text('Giỏ hàng đang trống'), findsOneWidget);
      expect(find.text('Gửi giỏ hàng'), findsNothing);
      await screenshot(tester, '05');
    });

    testWidgets('locks while submitting, keeps the cart on failure, then succeeds', (tester) async {
      final response = Completer<CartReceipt>();
      when(() => repository.submitCart(any())).thenAnswer((_) => response.future);
      await pumpPage(tester, const CartPage());
      await restoreCart(tester);

      await tester.tap(find.text('Gửi giỏ hàng'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Đang gửi...'), findsOneWidget);
      for (final icon in [Icons.add, Icons.remove, Icons.delete_outline]) {
        expect(button(tester, find.byIcon(icon).first).onPressed, isNull);
      }
      await screenshot(tester, '08-submitting');

      response.completeError(error);
      await tester.pumpAndSettle();
      expect(find.text('Chưa gửi được giỏ hàng'), findsOneWidget);
      expect(find.text(r'$6.47'), findsOneWidget);
      await screenshot(tester, '06');

      when(() => repository.submitCart(any()))
          .thenAnswer((_) async => const CartReceipt(id: 51, totalQuantity: 3));
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(find.text('Đã gửi giỏ hàng'), findsOneWidget);
      expect(find.text('Mã giỏ #51 · 3 sản phẩm'), findsOneWidget);
      expect(savedCart, isEmpty);
      await screenshot(tester, '03');
    });
  });
}

class ClearCurrentUserDataUseCaseFake extends Fake implements ClearCurrentUserDataUseCase {}
