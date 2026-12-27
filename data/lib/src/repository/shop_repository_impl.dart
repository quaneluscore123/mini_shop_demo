import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

import '../../data.dart';

@LazySingleton(as: ShopRepository)
class ShopRepositoryImpl implements ShopRepository {
  ShopRepositoryImpl(
    this._shopApiService,
    this._cartPreferences,
    this._productDataMapper,
    this._cartItemDataMapper,
  );

  final ShopApiService _shopApiService;
  final CartPreferences _cartPreferences;
  final ApiProductDataMapper _productDataMapper;
  final PreferenceCartItemDataMapper _cartItemDataMapper;

  @override
  Future<PagedList<Product>> getProducts({
    required String query,
    required int limit,
    required int skip,
  }) async {
    final response = query.isEmpty
        ? await _shopApiService.getProducts(limit: limit, skip: skip)
        : await _shopApiService.searchProducts(query: query, limit: limit, skip: skip);
    if (response == null) {
      throw const RemoteException(kind: RemoteExceptionKind.decodeError);
    }

    return PagedList(
      data: _productDataMapper.mapToListEntity(response.products),
      total: response.total,
    );
  }

  @override
  Future<CartReceipt> submitCart(List<CartItem> items) async {
    final response = await _shopApiService.addCart({
      for (final item in items) item.product.id: item.quantity,
    });
    if (response == null) {
      throw const RemoteException(kind: RemoteExceptionKind.decodeError);
    }

    return CartReceipt(id: response.id, totalQuantity: response.totalQuantity);
  }

  @override
  List<CartItem> getLocalCart() => _cartItemDataMapper.mapToListEntity(_cartPreferences.items);

  @override
  Future<void> saveLocalCart(List<CartItem> items) =>
      _cartPreferences.saveItems(_cartItemDataMapper.mapToListData(items));
}
