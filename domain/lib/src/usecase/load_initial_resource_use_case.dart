import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../domain.dart';

part 'load_initial_resource_use_case.freezed.dart';

@Injectable()
class LoadInitialResourceUseCase extends BaseSyncUseCase<
    LoadInitialResourceInput, LoadInitialResourceOutput> {
  const LoadInitialResourceUseCase();

  @protected
  @override
  LoadInitialResourceOutput buildUseCase(LoadInitialResourceInput input) {
    // The shop is public, so it opens without going through the login screen.
    return const LoadInitialResourceOutput(initialRoutes: [InitialAppRoute.shop]);
  }
}

@freezed
sealed class LoadInitialResourceInput extends BaseInput
    with _$LoadInitialResourceInput {
  const LoadInitialResourceInput._();
  const factory LoadInitialResourceInput() = _LoadInitialResourceInput;
}

@freezed
sealed class LoadInitialResourceOutput extends BaseOutput
    with _$LoadInitialResourceOutput {
  const LoadInitialResourceOutput._();

  const factory LoadInitialResourceOutput({
    @Default([InitialAppRoute.shop]) List<InitialAppRoute> initialRoutes,
  }) = _LoadInitialResourceOutput;
}
