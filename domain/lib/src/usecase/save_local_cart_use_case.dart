import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../domain.dart';

part 'save_local_cart_use_case.freezed.dart';

@Injectable()
class SaveLocalCartUseCase extends BaseFutureUseCase<SaveLocalCartInput, SaveLocalCartOutput> {
  const SaveLocalCartUseCase(this._repository);

  final ShopRepository _repository;

  @protected
  @override
  Future<SaveLocalCartOutput> buildUseCase(SaveLocalCartInput input) async {
    await _repository.saveLocalCart(input.items);

    return const SaveLocalCartOutput();
  }
}

@freezed
sealed class SaveLocalCartInput extends BaseInput with _$SaveLocalCartInput {
  const SaveLocalCartInput._();
  const factory SaveLocalCartInput({
    required List<CartItem> items,
  }) = _SaveLocalCartInput;
}

@freezed
sealed class SaveLocalCartOutput extends BaseOutput with _$SaveLocalCartOutput {
  const SaveLocalCartOutput._();
  const factory SaveLocalCartOutput() = _SaveLocalCartOutput;
}
