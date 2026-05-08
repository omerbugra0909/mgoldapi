import 'package:flutter_test/flutter_test.dart';
import 'package:mgoldapi/src/models/product_models.dart';

void main() {
  test('ProductType resolves enum values from API payloads', () {
    expect(ProductType.fromValue(1), ProductType.gold);
    expect(ProductType.fromValue(2), ProductType.silver);
    expect(ProductType.fromValue(3), ProductType.diamond);
  });
}
