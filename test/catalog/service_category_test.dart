import 'package:flutter_test/flutter_test.dart';
import 'package:khedma/src/catalog/domain/service_category.dart';

void main() {
  test('every stored key maps back to its category', () {
    for (final category in ServiceCategory.values) {
      expect(ServiceCategory.fromKey(category.key), category);
    }
  });

  test('a key this build does not know maps to null', () {
    expect(ServiceCategory.fromKey('space-travel'), isNull);
    expect(ServiceCategory.fromKey(''), isNull);
  });
}
