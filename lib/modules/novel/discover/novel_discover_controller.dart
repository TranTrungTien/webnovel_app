import 'package:flutter/animation.dart';
import 'package:get/get.dart';
import 'package:zai_x/app/controller/base_controller.dart';
import 'package:zai_x/models/novel/discover_model.dart';
import 'package:zai_x/models/novel/latest_model.dart';
import 'package:zai_x/requests/novel_request.dart';

class NovelDiscoverController extends BasePageController<NovelLatestModel> {
  final NovelRequest request = NovelRequest();
  final loadingMore = false.obs;
  bool _responseHasMore = false;
  bool _refreshPending = false;
  bool _pendingShowPageLoading = true;

  /// Options come from the active origin's normalized Discover capabilities.
  final channelOptions = <DiscoverChannelOptionModel>[].obs;
  final sortOptions = <DiscoverSortOptionModel>[].obs;
  final channel = ''.obs;

  final sort = ''.obs;

  /// false = Detailed Card List, true = 2-Column Visual Grid
  final isGridMode = false.obs;

  NovelDiscoverController() {
    pageSize = 20;
  }

  void selectChannel(String value) {
    if (channel.value == value) return;
    channel.value = value;
    _refreshForSelection();
  }

  void selectSort(String value) {
    if (sort.value == value) return;
    sort.value = value;
    _refreshForSelection();
  }

  void _refreshForSelection() {
    if (scrollController.hasClients) scrollController.jumpTo(0);
    list.clear();
    canLoadMore.value = false;
    pageEmpty.value = false;
    pageError.value = false;
    refreshData();
  }

  void toggleLayoutMode() {
    isGridMode.value = !isGridMode.value;
  }

  @override
  Future<List<NovelLatestModel>> getData(int page, int pageSize) async {
    final requestedChannel = channel.value;
    final requestedSort = sort.value;
    final response = await request.discover(
      channel: requestedChannel.isEmpty ? null : requestedChannel,
      sort: requestedSort.isEmpty ? null : requestedSort,
      page: page,
      size: pageSize,
    );
    if (requestedChannel != channel.value || requestedSort != sort.value) {
      _responseHasMore = false;
      return [];
    }
    _responseHasMore = response.hasMore;
    channelOptions.assignAll(response.capabilities.channels);
    final appliedChannel = response.channel;
    if (appliedChannel.isNotEmpty) channel.value = appliedChannel;
    final selectedChannel = channelOptions.firstWhereOrNull(
      (option) => option.id == channel.value,
    );
    sortOptions.assignAll(selectedChannel?.sorts ?? const []);
    if (response.sort.isNotEmpty) sort.value = response.sort;
    return response.novels;
  }

  @override
  bool? resolveHasMore(int page, List<NovelLatestModel> result) =>
      _responseHasMore;

  @override
  Future refreshData({bool showPageLoading = true}) async {
    if (loadding) {
      _refreshPending = true;
      _pendingShowPageLoading = showPageLoading;
      return;
    }
    currentPage = 1;
    await loadData(showPageLoading: showPageLoading);
  }

  @override
  Future loadData({bool showPageLoading = true}) async {
    var result = await super.loadData(showPageLoading: showPageLoading);
    while (_refreshPending && !loadding) {
      final pendingShowPageLoading = _pendingShowPageLoading;
      _refreshPending = false;
      currentPage = 1;
      result = await super.loadData(showPageLoading: pendingShowPageLoading);
    }
    return result;
  }

  Future<void> loadMoreFromButton() async {
    if (!canLoadMore.value || loadingMore.value || loadding) return;
    loadingMore.value = true;
    try {
      await loadData(showPageLoading: false);
    } finally {
      loadingMore.value = false;
    }
  }

  @override
  void scrollToTopOrRefresh() {
    if (loadding) return;
    if (scrollController.hasClients && scrollController.offset > 0) {
      scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.linear,
      );
    } else {
      refreshData();
    }
  }
}
