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
  final String? loadingMessage;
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
    this.loadingMessage,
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
            child: AppResponsive.constrainWidth(
              ListView.separated(
                padding: AppResponsive.scrollContentPadding(
                  context,
                  widget.padding ?? EdgeInsets.zero,
                ),
                controller: pageController.scrollController,
                itemCount: widget.header == null
                    ? pageController.list.length
                    : pageController.list.length + 1,
                itemBuilder: widget.header == null
                    ? widget.itemBuilder
                    : (context, index) {
                        if (index == 0) {
                          return widget.header!;
                        }
                        return widget.itemBuilder.call(context, index - 1);
                      },
                separatorBuilder: widget.header == null
                    ? (widget.separatorBuilder ??
                        (context, i) => const SizedBox())
                    : (context, index) {
                        if (index == 0) {
                          return const SizedBox();
                        }
                        return widget.separatorBuilder
                                ?.call(context, index - 1) ??
                            const SizedBox();
                      },
              ),
              maxWidth: AppResponsive.listContentMaxWidth,
            ),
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
      ),
    );
  }
}
