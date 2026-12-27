import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

import '../../../../../data.dart';

@Injectable()
class PreferenceCartItemDataMapper extends BaseDataMapper<PreferenceCartItemData, CartItem>
    with DataMapperMixin {
  @override
  CartItem mapToEntity(PreferenceCartItemData? data) {
    return CartItem(
      product: Product(
        id: data?.id ?? 0,
        title: data?.title ?? '',
        priceInCents: data?.priceInCents ?? 0,
        thumbnail: data?.thumbnail ?? '',
      ),
      quantity: data?.quantity ?? 1,
    );
  }

  @override
  PreferenceCartItemData mapToData(CartItem entity) {
    return PreferenceCartItemData(
      id: entity.product.id,
      title: entity.product.title,
      priceInCents: entity.product.priceInCents,
      thumbnail: entity.product.thumbnail,
      quantity: entity.quantity,
    );
  }
}
