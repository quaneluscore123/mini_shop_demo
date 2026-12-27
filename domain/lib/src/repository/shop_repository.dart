import '../../domain.dart';

abstract class ShopRepository {
  /// Returns the whole catalog when [query] is empty, otherwise the search result.
  Future<PagedList<Product>> getProducts({
    required String query,
    required int limit,
    required int skip,
  });

  Future<CartReceipt> submitCart(List<CartItem> items);

  List<CartItem> getLocalCart();

  Future<void> saveLocalCart(List<CartItem> items);
}
