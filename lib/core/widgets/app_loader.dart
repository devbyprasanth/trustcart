import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trustcart/core/theme/app_theme.dart';

/// Shared SpinKit loaders for consistent, polished loading states across the app.
class AppLoader extends StatelessWidget {
  const AppLoader({
    super.key,
    this.size = 44,
    this.color,
  }) : _isButton = false;

  /// Compact three-dot loader designed for buttons and inline actions.
  const AppLoader.button({
    super.key,
    this.size = 22,
    this.color = Colors.white,
  }) : _isButton = true;

  final double size;
  final Color? color;
  final bool _isButton;

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? AppTheme.primaryPurple;

    if (_isButton) {
      return SpinKitThreeBounce(
        color: effectiveColor,
        size: size,
      );
    }

    return SpinKitFadingCircle(
      color: effectiveColor,
      size: size,
    );
  }
}
