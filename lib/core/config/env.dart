/// Public Supabase settings, passed at build time:
///   flutter run --dart-define-from-file=.env
/// Only the URL and the public (publishable / anon) key belong here (NFR-06).
abstract final class Env {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  static bool get isConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  /// Shown on screen when the app was started without the .env values.
  static const missingMessage =
      'SUPABASE_URL / SUPABASE_ANON_KEY are missing.\n'
      'Run: flutter run --dart-define-from-file=.env';
}
