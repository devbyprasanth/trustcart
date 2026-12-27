import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:trustcart/core/theme/app_theme.dart';

/// Displays a user avatar from a local file path, network URL, or fallback.
class ProfileAvatarWidget extends StatelessWidget {
  const ProfileAvatarWidget({
    super.key,
    this.photoPath,
    this.photoUrl,
    this.displayName,
    this.radius = 30,
  });

  final String? photoPath;
  final String? photoUrl;
  final String? displayName;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final size = radius * 2;
    final hasLocalFile =
        photoPath != null && photoPath!.isNotEmpty && File(photoPath!).existsSync();
    final hasNetworkUrl = photoUrl != null && photoUrl!.isNotEmpty;

    Widget content;
    if (hasLocalFile) {
      content = Image.file(
        File(photoPath!),
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _buildFallback(),
      );
    } else if (hasNetworkUrl) {
      content = Image.network(
        photoUrl!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _buildFallback(),
      );
    } else {
      content = _buildFallback();
    }

    return ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: content,
      ),
    );
  }

  Widget _buildFallback() {
    final trimmed = displayName?.trim() ?? '';
    final initial = trimmed.isNotEmpty ? trimmed[0].toUpperCase() : null;

    return ColoredBox(
      color: AppTheme.primaryPurple.withValues(alpha: 0.12),
      child: Center(
        child: initial != null
            ? Text(
                initial,
                style: TextStyle(
                  fontSize: radius * 0.78,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.primaryPurple,
                ),
              )
            : Icon(
                Icons.person_rounded,
                size: radius * 1.05,
                color: AppTheme.primaryPurple,
              ),
      ),
    );
  }
}
