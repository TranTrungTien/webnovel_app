import 'package:flutter/widgets.dart';

/// Shared layout breakpoints and width constraints for phone, tablet and desktop.
class AppResponsive {
  AppResponsive._();

  static const double compactWidth = 600;
  static const double navigationRailWidth = 840;
  static const double splitViewWidth = 900;
  static const double listContentMaxWidth = 1120;
  static const double gridContentMaxWidth = 1440;
  static const double desktopScrollbarGutter = 8;

  /// Reserves breathing room for the desktop scrollbar beside list content.
  static EdgeInsetsGeometry scrollContentPadding(
    BuildContext context,
    EdgeInsetsGeometry padding,
  ) {
    if (MediaQuery.sizeOf(context).width < navigationRailWidth) return padding;
    return padding.add(
      const EdgeInsetsDirectional.only(end: desktopScrollbarGutter),
    );
  }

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
}
