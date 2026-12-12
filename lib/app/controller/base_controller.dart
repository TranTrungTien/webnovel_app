import 'dart:async';

import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/widgets.dart';
import 'package:zai_x/app/log.dart';

import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';

class BaseController extends GetxController {
  /// 加载中，更新页面
  var pageLoadding = false.obs;

  /// 加载中,不会更新页面
  var loadding = false;

  /// 空白页面
  var pageEmpty = false.obs;

  /// 页面错误
  var pageError = false.obs;

  /// 未登录
  var notLogin = false.obs;

  /// 错误信息
  var errorMsg = "".obs;

  Error? error;

  /// 显示错误
  /// * [msg] 错误信息
  /// * [showPageError] 显示页面错误
  /// * 只在第一页加载错误时showPageError=true，后续页加载错误时使用Toast弹出通知
  void handleError(Object exception, {bool showPageError = false}) {
    Log.logPrint(exception);
    var msg = exceptionToString(exception);
    if (exception is Error) {
      error = exception;
    }
    if (showPageError) {
      pageError.value = true;
      errorMsg.value = msg;
    } else {
      SmartDialog.showToast(exceptionToString(msg));
    }
  }

  String exceptionToString(Object exception) {
    return exception.toString().replaceAll("Exception:", "");
  }

  void onLogin() {}
  void onLogout() {}
}

class BaseDataController<T> extends BaseController {
  T? data;
  Future loadData() async {
    if (loadding) return;
    loadding = true;
    try {
      pageError.value = false;
      pageLoadding.value = true;
      error = null;
      var result = await getData();
      data = result;
    } catch (e) {
      handleError(exceptionToString(e), showPageError: true);
    } finally {
      loadding = false;
      pageLoadding.value = false;
    }
  }

  Future<T?> getData() async {
    return null;
  }
}

class BasePageController<T> extends BaseController {
  final ScrollController scrollController = ScrollController();
  final EasyRefreshController easyRefreshController = EasyRefreshController();
  int currentPage = 1;
  int count = 0;
  int maxPage = 0;
  int pageSize = 24;
  var canLoadMore = false.obs;
  var list = <T>[].obs;
  bool _hasLoadedOnce = false;
  bool _controllersDisposed = false;

  Future refreshData({bool showPageLoading = true}) async {
    if (loadding) return;
    currentPage = 1;
    await loadData(showPageLoading: showPageLoading);
  }

  /// Initial fetch is deliberately separate from EasyRefresh's pull header so
  /// the page-level loading state is the only indicator on first entry.
  Future loadInitialData() async {
    if (_hasLoadedOnce || loadding) return;
    await refreshData();
  }

  Future loadData({bool showPageLoading = true}) async {
    if (loadding) return IndicatorResult.success;
    loadding = true;
    try {
      pageError.value = false;
      if (list.isEmpty) pageEmpty.value = false;
      notLogin.value = false;
      error = null;
      final requestPage = currentPage;
      pageLoadding.value = showPageLoading && requestPage == 1 && list.isEmpty;

      var result = await getData(requestPage, pageSize);
      if (result.isNotEmpty) {
        currentPage = requestPage + 1;
        canLoadMore.value = resolveHasMore(requestPage, result) ?? true;
        pageEmpty.value = false;
      } else {
        canLoadMore.value = false;
        if (requestPage == 1) {
          pageEmpty.value = true;
        }
      }
      if (requestPage == 1) {
        list.value = result;
      } else {
        list.addAll(result);
      }
      _hasLoadedOnce = true;
      return result.isEmpty ? IndicatorResult.noMore : IndicatorResult.success;
    } catch (e) {
      handleError(e, showPageError: currentPage == 1 && list.isEmpty);
      return IndicatorResult.fail;
    } finally {
      loadding = false;
      pageLoadding.value = false;
    }
  }

  /// Adapts page loading results to EasyRefresh without changing the
  /// overridable `loadData` signature used by existing controllers.
  Future<IndicatorResult> loadMoreData() async {
    final result = await loadData(showPageLoading: false);
    if (result is IndicatorResult) return result;
    return canLoadMore.value ? IndicatorResult.success : IndicatorResult.noMore;
  }

  /// Lets APIs with explicit pagination metadata override the usual
  /// non-empty-page heuristic. Return null to keep the default behavior.
  bool? resolveHasMore(int page, List<T> result) => null;

  Future<List<T>> getData(int page, int pageSize) async {
    return [];
  }

  void scrollToTopOrRefresh() {
    // The page-level loader already represents the active first/API request.
    // Triggering EasyRefresh here as well shows a second compact indicator.
    if (loadding) return;
    if (scrollController.hasClients && scrollController.offset > 0) {
      scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.linear,
      );
    } else {
      easyRefreshController.callRefresh();
    }
  }

  @override
  void onClose() {
    if (!_controllersDisposed) {
      _controllersDisposed = true;
      scrollController.dispose();
      easyRefreshController.dispose();
    }
    super.onClose();
  }
}
