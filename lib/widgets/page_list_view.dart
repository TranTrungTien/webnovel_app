import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';
import 'package:zai_x/app/controller/base_controller.dart';
import 'package:zai_x/app/responsive.dart';
import 'package:zai_x/widgets/status/app_empty_widget.dart';
import 'package:zai_x/widgets/status/app_error_widget.dart';
import 'package:zai_x/widgets/status/app_loadding_widget.dart';
import 'package:zai_x/widgets/custom_header.dart';

import 'package:get/get.dart';

typedef IndexedWidgetBuilder = Widget Function(BuildContext context, int index);

class PageListView extends StatefulWidget {
  final BasePageController pageController;
  final IndexedWidgetBuilder itemBuilder;
  final IndexedWidgetBuilder? separatorBuilder;
  final EdgeInsets? padding;
  final bool firstRefresh;
  final Function()? onLoginSuccess;
  final bool showPageLoadding;
  final bool loadMore;
  final Widget? header;
  final Widget? trailing;
  final String? loadingMessage;
  final bool enableRefresh;
  const PageListView({
    required this.itemBuilder,
    required this.pageController,
    this.padding,
    this.firstRefresh = false,
    this.showPageLoadding = false,
    this.separatorBuilder,
    this.onLoginSuccess,
    this.loadMore = true,
    this.header,
    this.trailing,
    this.loadingMessage,
    this.enableRefresh = true,
    super.key,
  });

  @override
  State<PageListView> createState() => _PageListViewState();
}

class _PageListViewState extends State<PageListView> {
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
    return Obx(() {
      final list = AppResponsive.constrainWidth(
        ListView.separated(
          padding: AppResponsive.scrollContentPadding(
            context,
            widget.padding ?? EdgeInsets.zero,
          ),
          controller: pageController.scrollController,
          itemCount: pageController.list.length +
              (widget.header == null ? 0 : 1) +
              (widget.trailing == null ? 0 : 1),
          itemBuilder: (context, index) {
            final headerCount = widget.header == null ? 0 : 1;
            if (headerCount == 1 && index == 0) return widget.header!;
            final dataIndex = index - headerCount;
            if (dataIndex >= pageController.list.length) {
              return widget.trailing!;
            }
            return widget.itemBuilder.call(context, dataIndex);
          },
          separatorBuilder: (context, index) {
            if (widget.header != null && index == 0) return const SizedBox();
            final dataIndex = index - (widget.header == null ? 0 : 1);
            return widget.separatorBuilder?.call(context, dataIndex) ??
                const SizedBox();
          },
        ),
        maxWidth: AppResponsive.listContentMaxWidth,
      );
      final scrollable = widget.enableRefresh || widget.loadMore
          ? EasyRefresh(
              header: widget.enableRefresh ? paperPlaneHeader() : null,
              footer: widget.loadMore
                  ? paperPlaneFooter(
                      clamping: false, infiniteOffset: 70, triggerOffset: 70)
                  : null,
              controller: pageController.easyRefreshController,
              onLoad: widget.loadMore ? pageController.loadMoreData : null,
              onRefresh: widget.enableRefresh
                  ? () => pageController.refreshData(showPageLoading: false)
                  : null,
              child: list,
            )
          : list;

      return Stack(
        children: [
          scrollable,
          Visibility(
            visible: pageController.pageEmpty.value,
            child: AppEmptyWidget(
              onRefresh: () => pageController.refreshData(),
            ),
          ),
          Visibility(
            visible: ((widget.showPageLoadding || widget.firstRefresh) &&
                pageController.pageLoadding.value),
            child: AppLoaddingWidget(message: widget.loadingMessage),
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
      );
    });
  }
}
