class AppConfig {
  const AppConfig._();

  /// Dev: `flutter run --dart-define=API_BASE_URL=http://localhost:3000/api/v1`
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:3000/api/v1',
  );

  /// Public web origin used for shared links. Defaults to the API origin.
  static const String publicBaseUrl = String.fromEnvironment(
    'PUBLIC_BASE_URL',
  );

  /// Login-free schedule page customers open to see free/busy slots.
  /// Each owner has a unique [publicId] slug.
  static String publicScheduleUrlFor(String? publicId) {
    final base = publicBaseUrl.isNotEmpty
        ? publicBaseUrl
        : apiBaseUrl.replaceFirst(RegExp(r'/api/v1/?$'), '');
    final root = '${base.replaceFirst(RegExp(r'/+$'), '')}/schedule';
    if (publicId == null || publicId.isEmpty) return root;
    return '$root/${Uri.encodeComponent(publicId)}';
  }

  static String get publicScheduleUrl => publicScheduleUrlFor(null);
}
