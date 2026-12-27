import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../base/bloc/base_bloc_state.dart';

part 'shop_state.freezed.dart';

enum ShopStatus { loading, success, failure }

@freezed
sealed class ShopState extends BaseBlocState with _$ShopState {
  const ShopState._();
  const factory ShopState({
    @Default(ShopStatus.loading) ShopStatus status,
    @Default('') String query,
    @Default(<Product>[]) List<Product> products,

    /// `skip` of the page to load next. It counts what the server returned, not [products], which
    /// has no duplicates.
    @Default(0) int nextSkip,
    @Default(false) bool hasMore,
    @Default(false) bool isLoadingMore,
    @Default(false) bool isLoadMoreFailed,
  }) = _ShopState;

  bool get isEmpty => status == ShopStatus.success && products.isEmpty;
}
