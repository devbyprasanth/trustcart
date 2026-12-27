import 'package:url_launcher/url_launcher.dart';

/// Clean utility methods for launching native apps and external URLs.
class AppLauncher {
  const AppLauncher._();

  static Future<bool> _tryLaunch(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  /// Opens the native phone dialer with [phoneNumber] pre-filled.
  static Future<bool> openDialer(String phoneNumber) {
    final cleaned = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
    final uri = Uri(scheme: 'tel', path: cleaned);
    return _tryLaunch(uri);
  }

  /// Opens WhatsApp with an optional pre-filled [message].
  ///
  /// Tries the native `whatsapp://` scheme first, then falls back to `wa.me`.
  static Future<bool> openWhatsApp({
    required String phoneNumber,
    String? message,
  }) async {
    final digits = phoneNumber.replaceAll(RegExp(r'[^\d]'), '');
    final query = message != null && message.isNotEmpty
        ? '&text=${Uri.encodeComponent(message)}'
        : '';

    final nativeUri = Uri.parse('whatsapp://send?phone=$digits$query');
    if (await _tryLaunch(nativeUri)) return true;

    final fallbackQuery = message != null && message.isNotEmpty
        ? '?text=${Uri.encodeComponent(message)}'
        : '';
    final fallbackUri = Uri.parse('https://wa.me/$digits$fallbackQuery');
    return _tryLaunch(fallbackUri);
  }

  /// Opens the native email client with optional [subject] and [body].
  static Future<bool> openEmail({
    required String email,
    String? subject,
    String? body,
  }) {
    final params = <String>[
      if (subject != null && subject.isNotEmpty)
        'subject=${Uri.encodeComponent(subject)}',
      if (body != null && body.isNotEmpty) 'body=${Uri.encodeComponent(body)}',
    ];
    final query = params.isNotEmpty ? '?${params.join('&')}' : '';
    final uri = Uri.parse('mailto:$email$query');
    return _tryLaunch(uri);
  }

  /// Opens an external web [url] in the system browser.
  static Future<bool> openUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return Future.value(false);
    return _tryLaunch(uri);
  }
}
