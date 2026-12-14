import 'package:flutter_test/flutter_test.dart';
import 'package:khedma/src/catalog/domain/search_text.dart';

void main() {
  test('hamza forms fold to a plain alef', () {
    expect(normalizeForSearch('الأحوال'), normalizeForSearch('الاحوال'));
    expect(normalizeForSearch('إصدار'), normalizeForSearch('اصدار'));
    expect(normalizeForSearch('آمن'), normalizeForSearch('امن'));
  });

  test('taa marbuta and alef maqsura fold', () {
    expect(normalizeForSearch('بطاقة'), normalizeForSearch('بطاقه'));
    expect(normalizeForSearch('مستشفى'), normalizeForSearch('مستشفي'));
  });

  test('diacritics and tatweel are dropped', () {
    expect(normalizeForSearch('تَجْدِيد'), 'تجديد');
    expect(normalizeForSearch('تجـــديد'), 'تجديد');
  });

  test('latin text is lowercased and spacing collapsed', () {
    expect(normalizeForSearch('  Passport   Renewal '), 'passport renewal');
  });

  test('a query of only marks normalizes to empty', () {
    expect(normalizeForSearch('ًٌٍَ'), isEmpty);
  });
}
