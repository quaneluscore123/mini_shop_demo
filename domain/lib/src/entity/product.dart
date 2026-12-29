import 'package:freezed_annotation/freezed_annotation.dart';

part 'product.freezed.dart';

@freezed
sealed class Product with _$Product {
  const factory Product({
    required int id,
    @Default('') String title,
    @Default(0) int priceInCents,
    @Default('') String thumbnail,
  }) = _Product;
}
