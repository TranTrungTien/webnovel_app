import 'dart:async';

import 'package:zai_x/app/app_constant.dart';
import 'package:zai_x/app/controller/base_controller.dart';
import 'package:zai_x/app/event_bus.dart';
import 'package:zai_x/app/log.dart';
import 'package:zai_x/app/utils.dart';
import 'package:zai_x/models/db/novel_history.dart';
import 'package:zai_x/models/novel/novel_detail_model.dart';
import 'package:zai_x/requests/novel_request.dart';
import 'package:zai_x/requests/user_request.dart';
import 'package:zai_x/routes/app_navigator.dart';
import 'package:zai_x/services/db_service.dart';
import 'package:zai_x/services/user_service.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:zai_x/app/i18n.dart';
import 'package:share_plus/share_plus.dart';

class NovelDetailControler extends BaseController {
  final int novelId;
  NovelDetailControler(this.novelId);

  final NovelRequest request = NovelRequest();
  final UserRequest userRequest = UserRequest();

  Rx<NovelDetailInfo> detail = Rx<NovelDetailInfo>(NovelDetailInfo.empty());

  var expandDescription = false.obs;

  /// 是否已订阅
  var subscribeStatus = false.obs;

  /// 阅读记录
  Rx<NovelHistory?> history = Rx<NovelHistory?>(null);

  static const int _chapterPageSize = 50;
  int _chapterPage = 0;
  int totalChapterCount = 0;
  bool hasMoreChapters = false;
  final isLoadingMoreChapters = false.obs;
  final isLocatingHistory = false.obs;
  Future<List<NovelDetailChapter>>? _chapterPageRequest;

  /// 更新小说记录
  StreamSubscription<dynamic>? updateNovelSubscription;

  @override
  void onInit() {
    updateNovelSubscription = EventBus.instance.listen(
      EventBus.kUpdatedNovelHistory,
      (id) {
        if (id == novelId) {
          getHistory();
        }
      },
    );
    // 从本地读取订阅状态
    subscribeStatus.value =
        UserService.instance.subscribedNovelIds.contains(novelId);
    getHistory();
    loadDetail();
    loadSubscribeStatus();
    //updateSubscribeRead();
    super.onInit();
  }

  Future<void> refreshDetail() async {
    getHistory();
    await loadDetail();
    loadSubscribeStatus();
  }

  /// 更新订阅的阅读状态
  void updateSubscribeRead() {
    try {
      userRequest.subscribeRead(id: novelId, type: AppConstant.kTypeNovel);
    } catch (e) {
      Log.logPrint(e);
    }
  }

  @override
  void onClose() {
    updateNovelSubscription?.cancel();
    super.onClose();
  }

  void getHistory() {
    var novelHistory = DBService.instance.getNovelHistory(novelId);
    if (novelHistory != null) {
      history.value = novelHistory;
      history.update((val) {});
    }
  }

  /// 加载信息
  Future<void> loadDetail() async {
    if (loadding) return;
    try {
      loadding = true;
      pageLoadding.value = detail.value.novelId == 0;
      pageError.value = false;
      var result = await request.novelDetail(novelId: novelId);

      detail.value = NovelDetailInfo.fromJson(result.data);
      await loadChapter();
    } catch (e) {
      if (detail.value.novelId == 0) {
        pageError.value = true;
        errorMsg.value = e.toString();
      } else {
        SmartDialog.showToast("无法刷新小说信息:$e".ui);
      }
    } finally {
      loadding = false;
      pageLoadding.value = false;
    }
  }

  Future loadChapter() async {
    try {
      final result = await request.novelChapter(
        novelId: novelId,
        page: 1,
        pageSize: _chapterPageSize,
      );
      _chapterPage = result.page;
      totalChapterCount = result.total;
      hasMoreChapters = result.hasMore;
      detail.value.volume.value =
          result.volumes.map((e) => NovelDetailVolume.fromJson(e)).toList();
    } catch (e) {
      SmartDialog.showToast("无法读取小说章节:$e".ui);
    }
  }

  Future<void> loadMoreChapters() async {
    if (!hasMoreChapters || isLoadingMoreChapters.value) return;
    isLoadingMoreChapters.value = true;
    try {
      await _loadNextChapterPage();
    } catch (e) {
      SmartDialog.showToast("无法读取更多章节:$e".ui);
    } finally {
      isLoadingMoreChapters.value = false;
    }
  }

  Future<List<NovelDetailChapter>> _loadNextChapterPage() {
    final inFlight = _chapterPageRequest;
    if (inFlight != null) return inFlight;
    final request = _fetchNextChapterPage();
    final tracked = request.whenComplete(() => _chapterPageRequest = null);
    _chapterPageRequest = tracked;
    return tracked;
  }

  Future<List<NovelDetailChapter>> _fetchNextChapterPage() async {
    final result = await request.novelChapter(
      novelId: novelId,
      page: _chapterPage + 1,
      pageSize: _chapterPageSize,
    );
    final loaded = <NovelDetailChapter>[];
    for (final pageVolume in result.volumes) {
      final pageChapters = pageVolume.chapters
          .map((chapter) => NovelDetailChapter.fromJson(
                chapter,
                pageVolume.volumeId,
                pageVolume.volumeName,
                pageVolume.volumeOrder,
              ))
          .toList();
      loaded.addAll(pageChapters);
      final existing = detail.value.volume.firstWhereOrNull(
        (volume) => volume.volumeId == pageVolume.volumeId,
      );
      if (existing == null) {
        detail.value.volume.add(NovelDetailVolume(
          volumeId: pageVolume.volumeId,
          volumeName: pageVolume.volumeName,
          volumeOrder: pageVolume.volumeOrder,
          chapters: pageChapters,
        ));
      } else {
        existing.chapters.addAll(pageChapters);
      }
    }
    _chapterPage = result.page;
    totalChapterCount = result.total;
    hasMoreChapters = result.hasMore;
    detail.value.volume.refresh();
    return loaded;
  }

  /// 检查订阅状态
  void loadSubscribeStatus() async {
    try {
      var result = await userRequest.checkSubscribeStatus(
        objId: novelId,
        type: AppConstant.kTypeNovel,
      );
      subscribeStatus.value = result;
      if (subscribeStatus.value) {
        UserService.instance.subscribedNovelIds.add(novelId);
      } else {
        UserService.instance.subscribedNovelIds.remove(novelId);
      }
    } catch (e) {
      Log.logPrint(e);
    }
  }

  /// 查看评论
  void comment() {
    AppNavigator.toComment(objId: novelId, type: AppConstant.kTypeNovel);
  }

  ///  分享
  void share() {
    final title = detail.value.name.trim();
    if (title.isEmpty) return;
    final author = detail.value.authors.trim();
    final shareText = author.isNotEmpty ? '$title - $author' : title;
    SharePlus.instance.share(
      ShareParams(
        text: shareText,
        sharePositionOrigin: Utils.sharePositionOrigin(),
      ),
    );
  }

  /// 订阅
  void subscribe() async {
    var result = await (subscribeStatus.value
        ? UserService.instance
            .cancelSubscribe([novelId], AppConstant.kTypeNovel)
        : UserService.instance.addSubscribe([novelId], AppConstant.kTypeNovel));
    if (result) {
      subscribeStatus.value = !subscribeStatus.value;
    }
  }

  /// 下载
  void download() {
    AppNavigator.toNovelDownloadSelect(novelId);
  }

  /// 开始/继续阅读
  Future<void> read() async {
    if (detail.value.volume.isEmpty) {
      SmartDialog.showToast("没有可阅读的章节".ui);
      return;
    }
    if (detail.value.volume.first.chapters.isEmpty) {
      SmartDialog.showToast("没有可阅读的章节".ui);
      return;
    }
    //查找记录
    if (history.value != null && history.value!.chapterId != 0) {
      NovelDetailChapter? chapter;
      for (var volumeItem in detail.value.volume) {
        var chapterItem = volumeItem.chapters.firstWhereOrNull(
          (x) => x.chapterId == history.value!.chapterId,
        );
        if (chapterItem != null) {
          chapter = chapterItem;
          break;
        }
      }
      if (chapter != null) {
        List<NovelDetailChapter> chapters = [];
        for (var volume in detail.value.volume) {
          chapters.addAll(volume.chapters);
        }

        AppNavigator.toNovelReader(
          novelId: novelId,
          novelCover: detail.value.cover,
          novelTitle: detail.value.name,
          chapter: chapter,
          chapters: chapters,
          firstChapterPage: 1,
          lastChapterPage: _chapterPage,
          hasNextChapterPage: hasMoreChapters,
        );
      } else {
        await _readHistoryChapter(history.value!.chapterId);
      }
    } else {
      readStart();
    }
  }

  Future<void> readStart() async {
    //从头开始
    List<NovelDetailChapter> chapters = [];
    for (var volume in detail.value.volume) {
      chapters.addAll(volume.chapters);
    }
    var chapter = chapters.first;
    AppNavigator.toNovelReader(
      novelId: novelId,
      novelCover: detail.value.cover,
      novelTitle: detail.value.name,
      chapter: chapter,
      chapters: chapters,
      firstChapterPage: 1,
      lastChapterPage: _chapterPage,
      hasNextChapterPage: hasMoreChapters,
    );
  }

  Future<void> readChapter(
      NovelDetailVolume volume, NovelDetailChapter item) async {
    List<NovelDetailChapter> chapters = [];
    for (var volume in detail.value.volume) {
      chapters.addAll(volume.chapters);
    }

    AppNavigator.toNovelReader(
      novelId: novelId,
      novelCover: detail.value.cover,
      novelTitle: detail.value.name,
      chapters: chapters,
      chapter: item,
      firstChapterPage: 1,
      lastChapterPage: _chapterPage,
      hasNextChapterPage: hasMoreChapters,
    );
  }

  Future<void> _readHistoryChapter(int chapterId) async {
    isLocatingHistory.value = true;
    try {
      final page = await request.novelChapter(
        novelId: novelId,
        pageSize: _chapterPageSize,
        aroundChapterId: chapterId,
      );
      final chapters = page.volumes
          .expand((volume) =>
              volume.chapters.map((chapter) => NovelDetailChapter.fromJson(
                    chapter,
                    volume.volumeId,
                    volume.volumeName,
                    volume.volumeOrder,
                  )))
          .toList();
      final chapter =
          chapters.firstWhereOrNull((item) => item.chapterId == chapterId);
      if (chapter == null || chapters.isEmpty) {
        SmartDialog.showToast("未找到历史章节，将从头开始阅读".ui);
        readStart();
        return;
      }
      final pageCount = (page.total / page.pageSize).ceil();
      AppNavigator.toNovelReader(
        novelId: novelId,
        novelCover: detail.value.cover,
        novelTitle: detail.value.name,
        chapters: chapters,
        chapter: chapter,
        firstChapterPage: page.page,
        lastChapterPage: page.page,
        hasPreviousChapterPage: page.page > 1,
        hasNextChapterPage: page.page < pageCount,
      );
    } catch (e) {
      SmartDialog.showToast("无法定位历史章节:$e".ui);
    } finally {
      isLocatingHistory.value = false;
    }
  }

  void toAuthorDetail(String e) {
    AppNavigator.toNovelSearch(keyword: e);
  }

  void toCategoryDetail(String e) {
    AppNavigator.toNovelSearch(keyword: e);
  }
}
