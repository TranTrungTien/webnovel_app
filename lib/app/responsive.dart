import 'package:flutter/widgets.dart';

/// Shared layout breakpoints and width constraints for phone, tablet and desktop.
class AppResponsive {
  AppResponsive._();

  static const double compactWidth = 600;
  static const double navigationRailWidth = 840;
  static const double splitViewWidth = 900;
  static const double listContentMaxWidth = 1120;
  static const double gridContentMaxWidth = 1440;

  /// Calculates a safe column count from the space each tile needs.
  static int gridColumns(
    double width, {
    double minTileWidth = 144,
    double spacing = 12,
    double horizontalPadding = 0,
    int minColumns = 1,
    int maxColumns = 12,
  }) {
    final available = width - horizontalPadding;
    final count = ((available + spacing) / (minTileWidth + spacing)).floor();
    return count.clamp(minColumns, maxColumns).toInt();
  }

  static Widget constrainWidth(
    Widget child, {
    required double maxWidth,
  }) =>
      Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      );

  /// Keeps the scrollable viewport full-width while centering its page content.
  static Widget constrainScrollContent(
    Widget child, {
    required double maxWidth,
  }) =>
      Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: SizedBox(width: double.infinity, child: child),
        ),
      );

  /// Centers a scroll view's padded content without constraining its viewport.
  static EdgeInsets centeredScrollPadding({
    required double viewportWidth,
    required double maxContentWidth,
    required EdgeInsets padding,
  }) {
    final gutter =
        ((viewportWidth - maxContentWidth) / 2).clamp(0.0, double.infinity);
    return EdgeInsets.fromLTRB(
      gutter + padding.left,
      padding.top,
      gutter + padding.right,
      padding.bottom,
    );
  }
}
