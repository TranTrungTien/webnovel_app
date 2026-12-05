import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zai_x/app/app_style.dart';
import 'package:zai_x/app/responsive.dart';

class TabAppBar extends StatelessWidget implements PreferredSizeWidget {
  final List<Tab> tabs;
  final TabController? controller;
  final Widget? action;
  final VoidCallback? onSearchTap;
  final String? searchPlaceholder;
  final String? sectionTitle;

  const TabAppBar({
    required this.tabs,
    this.controller,
    this.action,
    this.onSearchTap,
    this.searchPlaceholder,
    this.sectionTitle,
    super.key,
  });

  bool get _isTwoTier => onSearchTap != null;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final topInset = MediaQuery.of(context).padding.top;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark
          ? SystemUiOverlayStyle.light.copyWith(
              systemNavigationBarColor: Colors.transparent,
            )
          : SystemUiOverlayStyle.dark.copyWith(
              systemNavigationBarColor: Colors.transparent,
            ),
      child: _isTwoTier
          ? _buildTwoTierHeader(context, theme, isDark, topInset)
          : _buildSingleTierHeader(context, theme, isDark, topInset),
    );
  }

  Widget _buildTwoTierHeader(
    BuildContext context,
    ThemeData theme,
    bool isDark,
    double topInset,
  ) {
    final pillColor = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.05);
    final hintColor = isDark ? Colors.white60 : Colors.black54;

    return Container(
      padding: EdgeInsets.only(top: topInset + 8),
      color: theme.scaffoldBackgroundColor,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppResponsive.constrainWidth(
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  if (sectionTitle != null) ...[
                    Text(
                      sectionTitle!,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Material(
                      color: pillColor,
                      borderRadius: BorderRadius.circular(22),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(22),
                        onTap: onSearchTap,
                        child: SizedBox(
                          height: 40,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: Row(
                              children: [
                                Icon(Icons.search_rounded,
                                    size: 20, color: hintColor),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    searchPlaceholder ?? "Tìm kiếm...",
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      color: hintColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            maxWidth: AppResponsive.listContentMaxWidth,
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: 40,
            child: TabBar(
              isScrollable: true,
              tabAlignment: TabAlignment.center,
              controller: controller,
              labelColor: theme.colorScheme.primary,
              unselectedLabelColor: isDark ? Colors.white70 : Colors.black87,
              labelStyle: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.bold,
              ),
              unselectedLabelStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
              labelPadding: const EdgeInsets.symmetric(horizontal: 14),
              indicatorSize: TabBarIndicatorSize.label,
              indicatorWeight: 2.5,
              indicatorColor: theme.colorScheme.primary,
              dividerColor: theme.dividerColor.withValues(alpha: 0.2),
              tabs: tabs,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSingleTierHeader(
    BuildContext context,
    ThemeData theme,
    bool isDark,
    double topInset,
  ) {
    return Container(
      padding: EdgeInsets.only(top: topInset, right: 4),
      height: 56 + topInset,
      child: Row(
        children: [
          Expanded(
            child: TabBar(
              isScrollable: true,
              controller: controller,
              labelColor: theme.colorScheme.primary,
              tabAlignment: TabAlignment.start,
              unselectedLabelColor: isDark ? Colors.white70 : Colors.black87,
              labelStyle: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              unselectedLabelStyle: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
              labelPadding: const EdgeInsets.symmetric(horizontal: 10),
              indicatorSize: TabBarIndicatorSize.tab,
              indicatorColor: Colors.transparent,
              dividerColor: Colors.transparent,
              tabs: tabs,
            ),
          ),
          action ?? const SizedBox(),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(
        (_isTwoTier ? 92 : 56) + AppStyle.statusBarHeight,
      );
}
