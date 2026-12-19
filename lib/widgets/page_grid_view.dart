import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';
import 'package:zai_x/app/controller/base_controller.dart';
import 'package:zai_x/app/responsive.dart';
import 'package:zai_x/widgets/status/app_empty_widget.dart';
import 'package:zai_x/widgets/status/app_error_widget.dart';
import 'package:zai_x/widgets/status/app_loadding_widget.dart';
import 'package:zai_x/widgets/custom_header.dart';

import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

import 'package:get/get.dart';

class PageGridView extends StatefulWidget {
  final BasePageController pageController;
  final IndexedWidgetBuilder itemBuilder;
  final EdgeInsets? padding;
  final bool firstRefresh;
  final Function()? onLoginSuccess;
  final bool showPageLoadding;
  final double crossAxisSpacing, mainAxisSpacing;
  final int crossAxisCount;
  final bool loadMore;
  final String? loadingMessage;
  const PageGridView({
    required this.itemBuilder,
    required this.pageController,
    this.padding,
    this.firstRefresh = false,
    this.showPageLoadding = false,
    this.onLoginSuccess,
    this.crossAxisSpacing = 0.0,
    this.mainAxisSpacing = 0.0,
    required this.crossAxisCount,
    this.loadMore = true,
    this.loadingMessage,
    super.key,
  });

  @override
  State<PageGridView> createState() => _PageGridViewState();
}

class _PageGridViewState extends State<PageGridView> {
  @override
  void initState() {
    super.initState();
    if (widget.firstRefresh) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.pageController.loadInitialData();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final pageController = widget.pageController;
    return Obx(
      () => Stack(
        children: [
          EasyRefresh(
            header: paperPlaneHeader(),
            footer: widget.loadMore
                ? paperPlaneFooter(
                    clamping: false, infiniteOffset: 70, triggerOffset: 70)
                : null,
            controller: pageController.easyRefreshController,
            onLoad: widget.loadMore ? pageController.loadMoreData : null,
            onRefresh: () => pageController.refreshData(showPageLoading: false),
            child: LayoutBuilder(builder: (context, constraints) {
              final basePadding = widget.padding ?? EdgeInsets.zero;
              final padding = AppResponsive.centeredScrollPadding(
                viewportWidth: constraints.maxWidth,
                maxContentWidth: AppResponsive.gridContentMaxWidth,
                padding: basePadding,
              );
              final contentWidth =
                  constraints.maxWidth < AppResponsive.gridContentMaxWidth
                      ? constraints.maxWidth
                      : AppResponsive.gridContentMaxWidth;
              final maxColumns = AppResponsive.gridColumns(
                contentWidth,
                minTileWidth: 136,
                spacing: widget.crossAxisSpacing,
                horizontalPadding: basePadding.horizontal,
              );
              return MasonryGridView.count(
                padding: padding,
                controller: pageController.scrollController,
                itemCount: pageController.list.length,
                itemBuilder: widget.itemBuilder,
                crossAxisCount:
                    widget.crossAxisCount.clamp(1, maxColumns).toInt(),
                crossAxisSpacing: widget.crossAxisSpacing,
                mainAxisSpacing: widget.mainAxisSpacing,
              );
            }),
          ),
          Visibility(
            visible: pageController.pageEmpty.value,
            child: AppEmptyWidget(
              onRefresh: () => pageController.refreshData(),
            ),
          ),
          Visibility(
            visible: ((widget.showPageLoadding || widget.firstRefresh) &&
                pageController.pageLoadding.value),
            child: AppLoaddingWidget(
              key: const ValueKey('page-grid-loading'),
              message: widget.loadingMessage,
            ),
          ),
          Visibility(
            visible: pageController.pageError.value,
            child: AppErrorWidget(
              errorMsg: pageController.errorMsg.value,
              error: pageController.error,
              onRefresh: () => pageController.refreshData(),
            ),
          ),
        ],
      ),
    );
  }
}
