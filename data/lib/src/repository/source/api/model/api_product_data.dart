import 'package:freezed_annotation/freezed_annotation.dart';

part 'api_product_data.freezed.dart';
part 'api_product_data.g.dart';

@freezed
sealed class ApiProductData with _$ApiProductData {
  const ApiProductData._();

  const factory ApiProductData({
    @JsonKey(name: 'id') required int id,
    @JsonKey(name: 'title') required String title,
    @JsonKey(name: 'price') required double price,
    @JsonKey(name: 'thumbnail') String? thumbnail,
  }) = _ApiProductData;

  factory ApiProductData.fromJson(Map<String, dynamic> json) => _$ApiProductDataFromJson(json);
}

@freezed
sealed class ApiProductPageData with _$ApiProductPageData {
  const ApiProductPageData._();

  const factory ApiProductPageData({
    @JsonKey(name: 'products') required List<ApiProductData> products,
    @JsonKey(name: 'total') required int total,
  }) = _ApiProductPageData;

  factory ApiProductPageData.fromJson(Map<String, dynamic> json) =>
      _$ApiProductPageDataFromJson(json);
}
