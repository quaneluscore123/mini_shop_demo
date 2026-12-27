import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../domain.dart';

part 'get_products_use_case.freezed.dart';

@Injectable()
class GetProductsUseCase extends BaseFutureUseCase<GetProductsInput, GetProductsOutput> {
  const GetProductsUseCase(this._repository);

  final ShopRepository _repository;

  @protected
  @override
  Future<GetProductsOutput> buildUseCase(GetProductsInput input) async {
    final page = await _repository.getProducts(
      query: input.query,
      limit: input.limit,
      skip: input.skip,
    );

    return GetProductsOutput(products: page.data, total: page.total ?? 0);
  }
}

@freezed
sealed class GetProductsInput extends BaseInput with _$GetProductsInput {
  const GetProductsInput._();
  const factory GetProductsInput({
    required int limit,
    required int skip,
    @Default('') String query,
  }) = _GetProductsInput;
}

@freezed
sealed class GetProductsOutput extends BaseOutput with _$GetProductsOutput {
  const GetProductsOutput._();
  const factory GetProductsOutput({
    @Default(<Product>[]) List<Product> products,
    @Default(0) int total,
  }) = _GetProductsOutput;
}
