/// A list of plants a user keeps: their favorites or their garden.
///
/// Each one is a subcollection of `users/{uid}` with one document per plant.
enum PlantCollection {
  favorites(path: 'favorites', legacyField: 'favorite', label: 'favorites'),
  garden(path: 'garden', legacyField: 'garden', label: 'garden');

  const PlantCollection({
    required this.path,
    required this.legacyField,
    required this.label,
  });

  /// Subcollection name under `users/{uid}`.
  final String path;

  /// The int array on `users/{uid}` that held this list before it moved to a
  /// subcollection. Moved over on first load by `LegacyPlantListMigration`.
  final String legacyField;

  /// Used in user-facing messages ("Could not load your garden").
  final String label;
}
