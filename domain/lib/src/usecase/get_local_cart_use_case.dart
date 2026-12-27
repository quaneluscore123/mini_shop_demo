import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../domain.dart';

part 'get_local_cart_use_case.freezed.dart';

@Injectable()
class GetLocalCartUseCase extends BaseSyncUseCase<GetLocalCartInput, GetLocalCartOutput> {
  const GetLocalCartUseCase(this._repository);

  final ShopRepository _repository;

  @protected
  @override
  GetLocalCartOutput buildUseCase(GetLocalCartInput input) {
    return GetLocalCartOutput(items: _repository.getLocalCart());
  }
}

@freezed
sealed class GetLocalCartInput extends BaseInput with _$GetLocalCartInput {
  const GetLocalCartInput._();
  const factory GetLocalCartInput() = _GetLocalCartInput;
}

@freezed
sealed class GetLocalCartOutput extends BaseOutput with _$GetLocalCartOutput {
  const GetLocalCartOutput._();
  const factory GetLocalCartOutput({
    @Default(<CartItem>[]) List<CartItem> items,
  }) = _GetLocalCartOutput;
}
