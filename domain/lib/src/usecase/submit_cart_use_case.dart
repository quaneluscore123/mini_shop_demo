import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../domain.dart';

part 'submit_cart_use_case.freezed.dart';

@Injectable()
class SubmitCartUseCase extends BaseFutureUseCase<SubmitCartInput, SubmitCartOutput> {
  const SubmitCartUseCase(this._repository);

  final ShopRepository _repository;

  @protected
  @override
  Future<SubmitCartOutput> buildUseCase(SubmitCartInput input) async {
    return SubmitCartOutput(receipt: await _repository.submitCart(input.items));
  }
}

@freezed
sealed class SubmitCartInput extends BaseInput with _$SubmitCartInput {
  const SubmitCartInput._();
  const factory SubmitCartInput({
    required List<CartItem> items,
  }) = _SubmitCartInput;
}

@freezed
sealed class SubmitCartOutput extends BaseOutput with _$SubmitCartOutput {
  const SubmitCartOutput._();
  const factory SubmitCartOutput({
    required CartReceipt receipt,
  }) = _SubmitCartOutput;
}
