import 'package:freezed_annotation/freezed_annotation.dart';

part 'preference_cart_item_data.freezed.dart';
part 'preference_cart_item_data.g.dart';

@freezed
sealed class PreferenceCartItemData with _$PreferenceCartItemData {
  const PreferenceCartItemData._();

  const factory PreferenceCartItemData({
    @JsonKey(name: 'id') required int id,
    @JsonKey(name: 'title') required String title,
    @JsonKey(name: 'priceInCents') required int priceInCents,
    @JsonKey(name: 'thumbnail') required String thumbnail,
    @JsonKey(name: 'quantity') required int quantity,
  }) = _PreferenceCartItemData;

  factory PreferenceCartItemData.fromJson(Map<String, dynamic> json) =>
      _$PreferenceCartItemDataFromJson(json);
}
