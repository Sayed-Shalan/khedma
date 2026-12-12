/// The kind of service, as the catalogue groups it.
///
/// Service names and descriptions are content (they would arrive from a
/// content API), but the set of categories is UI vocabulary: the filter chips
/// have to be labelled in the citizen's language, so the categories live here
/// as a fixed enum and the services carry only the [key].
enum ServiceCategory {
  civilStatus('civil-status'),
  health('health'),
  traffic('traffic'),
  business('business'),
  realEstate('real-estate'),
  social('social');

  const ServiceCategory(this.key);

  /// The value stored on a service row.
  final String key;

  /// The category for a stored key, or null when the content uses one this
  /// build does not know. Unknown categories stay reachable through "All"
  /// instead of disappearing from the catalogue.
  static ServiceCategory? fromKey(String key) {
    for (final category in values) {
      if (category.key == key) return category;
    }
    return null;
  }
}
