import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zai_x/widgets/adaptive_workspace.dart';
import 'package:zai_x/app/responsive.dart';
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
      final wide = constraints.maxWidth >= AppResponsive.navigationRailWidth;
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
                    // BottomNavigationBar uses an unbounded InkResponse, whose
                    // default circular splash spills outside the tab icon.
                    // Selection feedback is drawn tightly around activeIcon.
                    data: Theme.of(context).copyWith(
                      splashFactory: NoSplash.splashFactory,
                      splashColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                      hoverColor: Colors.transparent,
                      focusColor: Colors.transparent,
                    ),
                    child: BottomNavigationBar(
                      currentIndex: (() {
                        final idx = controller.navigationOrder
                            .indexOf(controller.index.value);
                        return idx >= 0 ? idx : 0;
                      })(),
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
                            activeIcon: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Theme.of(context)
                                    .colorScheme
                                    .primary
                                    .withValues(alpha: .09),
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: Icon(_activeIcons[i]),
                            ),
                            label: _labels[i].ui,
                          ),
                      ],
                    )),
          ));
    });
  }

  static const _labels = ['漫画', '发现', '轻小说', '书架', '我的', '画廊'];
  static const _icons = [
    Remix.book_2_line,
    Remix.compass_3_line,
    Remix.book_open_line,
    Remix.book_marked_line,
    Remix.user_smile_line,
    Icons.auto_stories_outlined,
  ];
  static const _activeIcons = [
    Remix.book_2_fill,
    Remix.compass_3_fill,
    Remix.book_open_fill,
    Remix.book_marked_fill,
    Remix.user_smile_fill,
    Icons.auto_stories,
  ];

  Widget _buildRail(BuildContext context) {
    final railSelectionShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );
    return Theme(
      // Material 2 NavigationRail hardcodes a circular InkResponse radius and
      // ignores indicatorShape for hover. Material 3 routes ink through the
      // configured custom border, keeping hover and selection rectangular.
      data: Theme.of(context).copyWith(
        // ignore: deprecated_member_use
        useMaterial3: true,
        navigationRailTheme: NavigationRailThemeData(
          useIndicator: true,
          indicatorColor: Colors.transparent,
          indicatorShape: railSelectionShape,
        ),
      ),
      child: NavigationRail(
        minWidth: 84,
        useIndicator: true,
        indicatorColor: Colors.transparent,
        indicatorShape: railSelectionShape,
        scrollable: true,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        labelType: NavigationRailLabelType.all,
        selectedIconTheme: IconThemeData(
          color: Theme.of(context).colorScheme.primary,
        ),
        unselectedIconTheme: IconThemeData(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        onDestinationSelected: (i) =>
            controller.setIndex(controller.navigationOrder[i]),
        selectedIndex: (() {
          final idx =
              controller.navigationOrder.indexOf(controller.index.value);
          return idx >= 0 ? idx : 0;
        })(),
        leading: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset('assets/images/zaimanhua_x.png',
                width: 40, height: 40),
          ),
        ),
        selectedLabelTextStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).colorScheme.primary,
        ),
        unselectedLabelTextStyle: TextStyle(
          fontSize: 12,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        destinations: [
          for (final i in controller.navigationOrder)
            NavigationRailDestination(
              icon: Icon(_icons[i]),
              selectedIcon: Icon(_activeIcons[i]),
              label: Text(_labels[i].ui),
            ),
        ],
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
