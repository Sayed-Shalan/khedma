import 'package:flutter_test/flutter_test.dart';
import 'package:khedma/src/catalog/data/fake_service_repository.dart';

void main() {
  late FakeServiceRepository repository;

  setUp(() {
    repository = FakeServiceRepository(latency: Duration.zero);
  });

  test('lists the full catalog', () async {
    final services = await repository.listServices();
    expect(services, hasLength(8));
    expect(services.map((s) => s.id), contains('passport-renewal'));
  });

  test('search matches Arabic names', () async {
    final results = await repository.search('جواز');
    expect(results.map((s) => s.id), ['passport-renewal']);
  });

  test('search matches English names case-insensitively', () async {
    final results = await repository.search('PASSPORT');
    expect(results.map((s) => s.id), ['passport-renewal']);
  });

  test('empty query returns everything', () async {
    final results = await repository.search('   ');
    expect(results, hasLength(8));
  });

  test('no match returns an empty list', () async {
    final results = await repository.search('nonexistent');
    expect(results, isEmpty);
  });
}
