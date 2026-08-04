import 'package:flutter/material.dart';

/// Breakpoints shared by every adaptive layout decision in the app.
///
/// mobile:  width <  [tablet]   — single column, bottom navigation, FAB.
/// tablet:  [tablet] <= width < [desktop] — split view, collapsed nav rail.
/// desktop: width >= [desktop]  — split view, extended sidebar.
class AdaptiveBreakpoints {
  const AdaptiveBreakpoints._();

  static const double tablet = 600;
  static const double desktop = 1024;
  static const double wideDesktop = 1280;
}

enum ScreenSize { mobile, tablet, desktop }

class AdaptiveLayoutHelper {
  const AdaptiveLayoutHelper._();

  static ScreenSize sizeOf(BuildContext context) =>
      sizeOfWidth(MediaQuery.sizeOf(context).width);

  static ScreenSize sizeOfWidth(double width) {
    if (width >= AdaptiveBreakpoints.desktop) return ScreenSize.desktop;
    if (width >= AdaptiveBreakpoints.tablet) return ScreenSize.tablet;
    return ScreenSize.mobile;
  }

  static bool isMobile(BuildContext context) =>
      sizeOf(context) == ScreenSize.mobile;

  static bool isTablet(BuildContext context) =>
      sizeOf(context) == ScreenSize.tablet;

  static bool isDesktop(BuildContext context) =>
      sizeOf(context) == ScreenSize.desktop;

  /// True from the tablet breakpoint up — the point at which split-screen
  /// layouts (list + detail pane) replace single-column, push-based nav.
  static bool isAtLeastTablet(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= AdaptiveBreakpoints.tablet;
}

/// Picks one of three builders based on the current [ScreenSize].
/// `tablet` falls back to `desktop` when omitted, since most screens only
/// need a "compact vs. split" distinction.
class AdaptiveLayoutBuilder extends StatelessWidget {
  const AdaptiveLayoutBuilder({
    super.key,
    required this.mobile,
    this.tablet,
    required this.desktop,
  });

  final WidgetBuilder mobile;
  final WidgetBuilder? tablet;
  final WidgetBuilder desktop;

  @override
  Widget build(BuildContext context) {
    switch (AdaptiveLayoutHelper.sizeOf(context)) {
      case ScreenSize.mobile:
        return mobile(context);
      case ScreenSize.tablet:
        return (tablet ?? desktop)(context);
      case ScreenSize.desktop:
        return desktop(context);
    }
  }
}
