import 'package:freezed_annotation/freezed_annotation.dart';

part 'crypto_model.freezed.dart';
//part 'crypto_model.g.dart';

@freezed
abstract class CryptoModel with _$CryptoModel {
  const factory CryptoModel({
    required String name,
    required String symbol,
    required double price,
    required double change,
  }) = _CryptoModel;
}
