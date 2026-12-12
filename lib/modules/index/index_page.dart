import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zai_x/widgets/adaptive_workspace.dart';
import 'package:zai_x/modules/common/empty_page.dart';
import 'package:zai_x/modules/index/index_controller.dart';
import 'package:zai_x/routes/app_navigator.dart';
import 'package:zai_x/routes/app_pages.dart';
import 'package:get/get.dart';
import 'package:remixicon/remixicon.dart';
import 'package:zai_x/app/i18n.dart';

class IndexPage extends GetView<IndexController> {
  const IndexPage({super.key});

  @override
  Widget build(BuildContext context) {
    final content = _buildContentNavigator();
    final indexStack = _buildIndexStack();
    return LayoutBuilder(builder: (context, constraints) {
      final wide = constraints.maxWidth >= 840;
      return Obx(() => Scaffold(
            body: Row(
              children: [
                SizedBox(
                  width: wide ? 84 : 0,
                  child: wide ? _buildRail(context) : const SizedBox.shrink(),
                ),
                Expanded(
                  child: AdaptiveWorkspace(
                    primary: indexStack,
                    detail: content,
                    showDetail: controller.showContent.value,
                  ),
                ),
              ],
            ),
            bottomNavigationBar: wide || controller.showContent.value
                ? null
                : Theme(
                    // Keep the original BottomNavigationBar layout while
                    // preventing its unbounded InkResponse from painting a
                    // circular hover/splash outside the destination.
                    data: Theme.of(context).copyWith(
                      splashFactory: NoSplash.splashFactory,
                      hoverColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                    ),
                    child: BottomNavigationBar(
                      currentIndex: controller.navigationOrder
                          .indexOf(controller.index.value),
                      onTap: (i) =>
                          controller.setIndex(controller.navigationOrder[i]),
                      type: BottomNavigationBarType.fixed,
                      showSelectedLabels: true,
                      showUnselectedLabels: true,
                      selectedFontSize: 12,
                      unselectedFontSize: 12,
                      backgroundColor:
                          Theme.of(context).scaffoldBackgroundColor,
                      elevation: 4,
                      items: [
                        for (final i in controller.navigationOrder)
                          BottomNavigationBarItem(
                            icon: Icon(_icons[i]),
                            activeIcon: Icon(_activeIcons[i]),
                            label: _labels[i].ui,
                          ),
                      ],
                    ),
                  ),
          ));
    });
  }

  static const _labels = ['漫画', '发现', '轻小说', '书架', '我的', '画廊'];
  static const _icons = [
    Remix.book_2_line,
    Remix.article_line,
    Remix.book_open_line,
    Remix.book_marked_line,
    Remix.user_smile_line,
    Icons.auto_stories_outlined,
  ];
  static const _activeIcons = [
    Remix.book_2_fill,
    Remix.article_fill,
    Remix.book_open_fill,
    Remix.book_marked_fill,
    Remix.user_smile_fill,
    Icons.auto_stories,
  ];

  Widget _buildRail(BuildContext context) {
    return _AreaHoverNavigationRail(
      navigationOrder: controller.navigationOrder,
      selectedIndex: controller.navigationOrder.indexOf(controller.index.value),
      onDestinationSelected: (i) =>
          controller.setIndex(controller.navigationOrder[i]),
      leading: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.asset('assets/images/zaimanhua_x.png',
              width: 40, height: 40),
        ),
      ),
    );
  }

  Widget _buildIndexStack() {
    return Obx(
      () => IndexedStack(
        key: controller.indexKey,
        index: controller.index.value,
        children: [
          for (var i = 0; i < controller.pages.length; i++)
            TickerMode(
              key: ValueKey(i),
              enabled: controller.index.value == i,
              child: controller.pages[i],
            ),
        ],
      ),
    );
  }

  /// 子路由
  Widget _buildContentNavigator() {
    /// 拦截子路由的返回
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          // 阅读器等主路由刚关闭时，忽略紧跟着的重复返回事件，
          // 否则会把子路由的详情页(选集页面)一起退掉，直接掉回底部分页。
          if (AppNavigator.justClosedMainRoute) {
            return;
          }
          if (Navigator.canPop(Get.context!)) {
            Get.back();
            return;
          } else if (AppNavigator.subNavigatorKey!.currentState!.canPop()) {
            AppNavigator.subNavigatorKey!.currentState!.pop();
            return;
          }

          if (controller.doubleClickExit) {
            controller.doubleClickTimer?.cancel();
            SystemNavigator.pop();
            return;
          }
          controller.setDoubleExitFlag();
        }
      },
      // onWillPop: () async {
      //   if (Navigator.canPop(Get.context!)) {
      //     return true;
      //   }
      //   if (AppNavigator.subNavigatorKey!.currentState!.canPop()) {
      //     AppNavigator.subNavigatorKey!.currentState!.pop();
      //     return false;
      //   }
      //   return true;
      // },
      child: ClipRect(
        child: Navigator(
          key: AppNavigator.subNavigatorKey,
          initialRoute: '/',
          onUnknownRoute: (settings) => GetPageRoute(
            page: () => const EmptyPage(),
          ),
          observers: [
            SubNavigatorObserver(),
          ],
          onGenerateRoute: AppPages.generateSubRoute,
        ),
      ),
    );
  }
}

/// 子路由监听
class SubNavigatorObserver extends NavigatorObserver {
  @override
  void didPush(Route route, Route? previousRoute) {
    super.didPush(route, previousRoute);
    if (previousRoute != null) {
      var routeName = route.settings.name ?? "";
      AppNavigator.currentContentRouteName = routeName;
      Get.find<IndexController>().showContent.value = routeName != '/';
    }
  }

  @override
  void didPop(Route route, Route? previousRoute) {
    super.didPop(route, previousRoute);

    var routeName = previousRoute?.settings.name ?? "";
    AppNavigator.currentContentRouteName = routeName;
    Get.find<IndexController>().showContent.value = routeName != '/';
  }
}

class _AreaHoverNavigationRail extends StatefulWidget {
  const _AreaHoverNavigationRail({
    required this.navigationOrder,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.leading,
  });

  final List<int> navigationOrder;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final Widget leading;

  @override
  State<_AreaHoverNavigationRail> createState() =>
      _AreaHoverNavigationRailState();
}

class _AreaHoverNavigationRailState extends State<_AreaHoverNavigationRail> {
  final _railKey = GlobalKey();
  late List<GlobalKey> _iconKeys;
  late List<GlobalKey> _labelKeys;
  Rect? _hoverRect;
  int? _hoveredIndex;

  @override
  void initState() {
    super.initState();
    _makeDestinationKeys();
  }

  @override
  void didUpdateWidget(covariant _AreaHoverNavigationRail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.navigationOrder.length != widget.navigationOrder.length) {
      _makeDestinationKeys();
      _hoverRect = null;
      _hoveredIndex = null;
    }
  }

  void _makeDestinationKeys() {
    _iconKeys =
        List.generate(widget.navigationOrder.length, (_) => GlobalKey());
    _labelKeys =
        List.generate(widget.navigationOrder.length, (_) => GlobalKey());
  }

  Rect? _destinationRect(int index, RenderBox railBox) {
    final iconObject = _iconKeys[index].currentContext?.findRenderObject();
    final labelObject = _labelKeys[index].currentContext?.findRenderObject();
    if (iconObject is! RenderBox || labelObject is! RenderBox) return null;

    final iconTop =
        railBox.globalToLocal(iconObject.localToGlobal(Offset.zero)).dy;
    final labelBottom = railBox
        .globalToLocal(
            labelObject.localToGlobal(Offset(0, labelObject.size.height)))
        .dy;
    return Rect.fromLTRB(
      4,
      (iconTop - 5).clamp(0, railBox.size.height),
      railBox.size.width - 4,
      (labelBottom + 5).clamp(0, railBox.size.height),
    );
  }

  void _updateHover(PointerHoverEvent event) {
    final railObject = _railKey.currentContext?.findRenderObject();
    if (railObject is! RenderBox) return;

    for (var i = 0; i < widget.navigationOrder.length; i++) {
      final rect = _destinationRect(i, railObject);
      if (rect != null && rect.contains(event.localPosition)) {
        if (_hoveredIndex != i || _hoverRect != rect) {
          setState(() {
            _hoveredIndex = i;
            _hoverRect = rect;
          });
        }
        return;
      }
    }
    if (_hoveredIndex != null) {
      setState(() {
        _hoveredIndex = null;
        _hoverRect = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final railShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );
    final transparentPrimary = theme.colorScheme.copyWith(
      primary: primary.withValues(alpha: 0),
    );

    return Material(
      color: theme.scaffoldBackgroundColor,
      child: MouseRegion(
        key: _railKey,
        onHover: _updateHover,
        onExit: (_) {
          if (_hoveredIndex != null) {
            setState(() {
              _hoveredIndex = null;
              _hoverRect = null;
            });
          }
        },
        child: Stack(
          children: [
            if (_hoverRect case final rect?)
              AnimatedPositioned.fromRect(
                duration: const Duration(milliseconds: 100),
                curve: Curves.easeOut,
                rect: rect,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: primary.withValues(alpha: .10),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            Theme(
              data: theme.copyWith(
                // ignore: deprecated_member_use
                useMaterial3: true,
                colorScheme: transparentPrimary,
                navigationRailTheme: NavigationRailThemeData(
                  useIndicator: true,
                  indicatorColor: Colors.transparent,
                  indicatorShape: railShape,
                ),
              ),
              child: NavigationRail(
                minWidth: 84,
                useIndicator: true,
                indicatorColor: Colors.transparent,
                indicatorShape: railShape,
                scrollable: true,
                backgroundColor: Colors.transparent,
                labelType: NavigationRailLabelType.all,
                selectedIconTheme: IconThemeData(color: primary),
                unselectedIconTheme: IconThemeData(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                onDestinationSelected: widget.onDestinationSelected,
                selectedIndex: widget.selectedIndex,
                leading: widget.leading,
                selectedLabelTextStyle: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurface,
                ),
                unselectedLabelTextStyle: TextStyle(
                  fontSize: 12,
                  color: theme.colorScheme.onSurface,
                ),
                destinations: [
                  for (var position = 0;
                      position < widget.navigationOrder.length;
                      position++)
                    NavigationRailDestination(
                      icon: KeyedSubtree(
                        key: _iconKeys[position],
                        child: Icon(
                            IndexPage._icons[widget.navigationOrder[position]]),
                      ),
                      selectedIcon: Icon(IndexPage
                          ._activeIcons[widget.navigationOrder[position]]),
                      label: KeyedSubtree(
                        key: _labelKeys[position],
                        child: Text(IndexPage
                            ._labels[widget.navigationOrder[position]].ui),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
