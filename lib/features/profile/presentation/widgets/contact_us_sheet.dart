import 'package:material_ui/material_ui.dart';
import 'package:trustcart/core/constants/api_constants.dart';
import 'package:trustcart/core/responsive/responsive_layout.dart';
import 'package:trustcart/core/theme/app_theme.dart';
import 'package:trustcart/core/utils/app_launcher.dart';

/// Opens a modal bottom sheet with native Call, WhatsApp, and Email options.
Future<void> showContactUsSheet(BuildContext context) {
  final messenger = ScaffoldMessenger.of(context);

  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    constraints: const BoxConstraints(maxWidth: Breakpoints.tablet),
    builder: (sheetContext) => _ContactUsSheet(messenger: messenger),
  );
}

class _ContactUsSheet extends StatelessWidget {
  const _ContactUsSheet({required this.messenger});

  final ScaffoldMessengerState messenger;

  static const Color _whatsAppGreen = Color(0xFF25D366);
  static const String _whatsAppMessage =
      'Hi TrustCart team, I need help with my order.';
  static const String _emailSubject = 'Support Request - TrustCart';
  static const String _emailBody = 'Hi TrustCart team,\n\nI need help with: ';

  Future<void> _launch(
    BuildContext sheetContext, {
    required Future<bool> Function() action,
    required String errorMessage,
  }) async {
    Navigator.of(sheetContext).pop();
    final launched = await action();
    if (!launched) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            duration: const Duration(seconds: 3),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const settings = ApiConstants.settings;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Contact Us',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Choose how you would like to reach ${ApiConstants.appName}.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.textMuted,
              ),
            ),
            const SizedBox(height: 16),
            _ContactOptionTile(
              icon: Icons.call_rounded,
              iconColor: AppTheme.primaryPurple,
              title: 'Call Us',
              subtitle: settings.phone,
              onTap: () => _launch(
                context,
                action: () => AppLauncher.openDialer(settings.phone),
                errorMessage: 'Unable to open the phone dialer.',
              ),
            ),
            const SizedBox(height: 10),
            _ContactOptionTile(
              icon: Icons.chat_rounded,
              iconColor: _whatsAppGreen,
              title: 'WhatsApp',
              subtitle: settings.whatsapp,
              onTap: () => _launch(
                context,
                action: () => AppLauncher.openWhatsApp(
                  phoneNumber: settings.whatsapp,
                  message: _whatsAppMessage,
                ),
                errorMessage: 'WhatsApp is not available on this device.',
              ),
            ),
            const SizedBox(height: 10),
            _ContactOptionTile(
              icon: Icons.mail_rounded,
              iconColor: AppTheme.accentAmber,
              title: 'Mail Us',
              subtitle: settings.email,
              onTap: () => _launch(
                context,
                action: () => AppLauncher.openEmail(
                  email: settings.email,
                  subject: _emailSubject,
                  body: _emailBody,
                ),
                errorMessage: 'No email app found on this device.',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContactOptionTile extends StatelessWidget {
  const _ContactOptionTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: AppTheme.surfaceLight,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.borderSubtle),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppTheme.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
