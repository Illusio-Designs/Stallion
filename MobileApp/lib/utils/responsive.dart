import 'package:flutter/material.dart';

/// Shared breakpoints for phone / tablet / landscape layouts.
abstract final class Breakpoints {
  static const double phone = 600;
  static const double tablet = 840;
  static const double contentMax = 1100;
  static const double formMax = 560;
  static const double authCardMax = 420;
  static const double filterPanelMax = 400;
}

extension ResponsiveContext on BuildContext {
  Size get screenSize => MediaQuery.sizeOf(this);

  double get screenWidth => screenSize.width;

  double get screenHeight => screenSize.height;

  bool get isPhone => shortestSide < Breakpoints.phone;

  bool get isTablet => shortestSide >= Breakpoints.phone;

  bool get isLandscape =>
      MediaQuery.orientationOf(this) == Orientation.landscape;

  double get shortestSide => screenSize.shortestSide;

  /// Keyboard + system inset padding for scrollable forms.
  EdgeInsets get scrollableViewInsets {
    final view = MediaQuery.viewInsetsOf(this);
    final padding = MediaQuery.paddingOf(this);
    return EdgeInsets.only(
      left: padding.left,
      right: padding.right,
      top: padding.top,
      bottom: padding.bottom + view.bottom,
    );
  }

  /// Grid / KPI column count: 2 on phone, up to [maxColumns] on tablet+.
  int kpiColumns({int maxColumns = 4}) {
    if (screenWidth >= Breakpoints.tablet) return maxColumns;
    if (screenWidth >= Breakpoints.phone) return 3.clamp(2, maxColumns);
    return 2;
  }

  /// Product grid columns for shop / catalogs.
  int productColumns() {
    if (screenWidth >= 1100) return 4;
    if (screenWidth >= Breakpoints.tablet) return 3;
    if (screenWidth >= Breakpoints.phone && isLandscape) return 3;
    return 2;
  }

  /// Adaptive image height that shrinks in landscape / short viewports.
  double adaptiveImageHeight({double preferred = 300, double min = 160}) {
    final cap = screenHeight * (isLandscape ? 0.35 : 0.4);
    return preferred.clamp(min, cap);
  }
}

/// Centers [child] and caps width so tablet/landscape layouts don't stretch.
class ResponsiveContent extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;
  final Alignment alignment;

  const ResponsiveContent({
    super.key,
    required this.child,
    this.maxWidth = Breakpoints.contentMax,
    this.padding,
    this.alignment = Alignment.topCenter,
  });

  /// Narrow form content (auth, profile, add/edit screens).
  const ResponsiveContent.form({
    super.key,
    required this.child,
    this.padding,
    this.alignment = Alignment.topCenter,
  }) : maxWidth = Breakpoints.formMax;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: padding != null
            ? Padding(padding: padding!, child: child)
            : child,
      ),
    );
  }
}
