import 'package:url_launcher/url_launcher.dart';

/// Opens a URL outside the app. Replaced in tests.
typedef UrlOpener = Future<bool> Function(Uri uri);

/// Opens [uri] in the matching app (dialer, store, browser).
Future<bool> openExternally(Uri uri) async {
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}
