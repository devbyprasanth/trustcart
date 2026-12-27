import 'package:material_ui/material_ui.dart';

/// Screen width breakpoints for responsive layouts.
class Breakpoints {
  const Breakpoints._();

  static const double mobile = 600;
  static const double tablet = 1024;
  static const double maxContentWidth = 1280;
}

/// Returns the number of product grid columns appropriate for [width].
int gridColumnsForWidth(double width) {
  if (width >= Breakpoints.tablet) return 4;
  if (width >= Breakpoints.mobile) return 3;
  return 2;
}

/// Returns adaptive horizontal page padding for [width].
double horizontalPaddingForWidth(double width) {
  if (width >= Breakpoints.tablet) return 32;
  if (width >= Breakpoints.mobile) return 24;
  return 10;
}

/// Returns a balanced product card aspect ratio (keeps 1:1 image + details).
double cardAspectRatioForWidth(double width) {
  if (width >= Breakpoints.tablet) return 0.68;
  if (width >= Breakpoints.mobile) return 0.62;
  return 0.59;
}

/// Renders different layouts for mobile, tablet, and desktop screen sizes.
class ResponsiveLayout extends StatelessWidget {
  const ResponsiveLayout({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
  });

  final Widget mobile;
  final Widget? tablet;
  final Widget? desktop;

  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < Breakpoints.mobile;

  static bool isTablet(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return width >= Breakpoints.mobile && width < Breakpoints.tablet;
  }

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= Breakpoints.tablet;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= Breakpoints.tablet && desktop != null) {
          return desktop!;
        }
        if (constraints.maxWidth >= Breakpoints.mobile && tablet != null) {
          return tablet!;
        }
        return mobile;
      },
    );
  }
}
