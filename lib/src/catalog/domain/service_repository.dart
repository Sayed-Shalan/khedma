import 'gov_service.dart';

/// Read access to the service catalog.
abstract interface class ServiceRepository {
  Future<List<GovService>> listServices();

  /// Matches the query against Arabic and English names. Case-insensitive
  /// for English; Arabic matches by substring on the raw text.
  Future<List<GovService>> search(String query);
}
