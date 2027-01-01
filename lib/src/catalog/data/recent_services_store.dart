import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// The services the citizen opened most recently, newest first.
///
/// The catalog is a list of services someone browses once and then returns to
/// for one of them. Remembering the last few is the difference between finding
/// it again and searching for it again.
class RecentServicesStore {
  RecentServicesStore({this.maxEntries = 5});

  final int maxEntries;

  static const _key = 'khedma_recent_services';

  Future<List<String>> read() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return const [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return [for (final id in decoded) id as String];
    } on Object {
      // A corrupted list is not worth a broken catalog.
      await prefs.remove(_key);
      return const [];
    }
  }

  /// Records [serviceId] as the most recent, dropping the oldest beyond
  /// [maxEntries] and any earlier appearance of the same service.
  Future<void> record(String serviceId) async {
    final current = await read();
    final next = [
      serviceId,
      ...current.where((id) => id != serviceId),
    ].take(maxEntries).toList();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(next));
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
