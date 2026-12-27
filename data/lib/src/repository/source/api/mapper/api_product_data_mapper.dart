import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

import '../../../../../data.dart';

@Injectable()
class ApiProductDataMapper extends BaseDataMapper<ApiProductData, Product> {
  @override
  Product mapToEntity(ApiProductData? data) {
    return Product(
      id: data?.id ?? 0,
      title: data?.title ?? '',
      priceInCents: ((data?.price ?? 0) * 100).round(),
      thumbnail: data?.thumbnail ?? '',
    );
  }
}
