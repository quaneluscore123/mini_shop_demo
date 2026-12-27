import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../base/bloc/base_bloc_event.dart';

part 'shop_event.freezed.dart';

abstract class ShopEvent extends BaseBlocEvent {
  const ShopEvent();
}

@freezed
sealed class ShopInitiated extends ShopEvent with _$ShopInitiated {
  const ShopInitiated._();
  const factory ShopInitiated() = _ShopInitiated;
}

@freezed
sealed class ShopSearchChanged extends ShopEvent with _$ShopSearchChanged {
  const ShopSearchChanged._();
  const factory ShopSearchChanged({
    required String query,

    /// Skips the typing delay, e.g. when the user clears the keyword.
    @Default(false) bool isImmediate,
  }) = _ShopSearchChanged;
}

/// Loads the first page again after it failed.
@freezed
sealed class ShopFirstPageRetried extends ShopEvent with _$ShopFirstPageRetried {
  const ShopFirstPageRetried._();
  const factory ShopFirstPageRetried() = _ShopFirstPageRetried;
}

@freezed
sealed class ShopNextPageRequested extends ShopEvent with _$ShopNextPageRequested {
  const ShopNextPageRequested._();
  const factory ShopNextPageRequested({
    /// Only an explicit retry may load again after a failure, scrolling may not.
    @Default(false) bool isRetry,
  }) = _ShopNextPageRequested;
}
