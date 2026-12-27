import 'package:freezed_annotation/freezed_annotation.dart';

part 'api_cart_receipt_data.freezed.dart';
part 'api_cart_receipt_data.g.dart';

@freezed
sealed class ApiCartReceiptData with _$ApiCartReceiptData {
  const ApiCartReceiptData._();

  const factory ApiCartReceiptData({
    @JsonKey(name: 'id') required int id,
    @JsonKey(name: 'totalQuantity') required int totalQuantity,
  }) = _ApiCartReceiptData;

  factory ApiCartReceiptData.fromJson(Map<String, dynamic> json) =>
      _$ApiCartReceiptDataFromJson(json);
}
