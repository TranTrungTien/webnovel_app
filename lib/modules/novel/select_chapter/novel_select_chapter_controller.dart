import 'package:zai_x/app/controller/base_controller.dart';
import 'package:zai_x/models/novel/novel_detail_model.dart';

import 'package:zai_x/requests/novel_request.dart';
import 'package:zai_x/routes/app_navigator.dart';
import 'package:zai_x/services/novel_download_service.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:zai_x/app/i18n.dart';

class NovelSelectChapterController extends BaseController {
  final int novelId;
  NovelSelectChapterController(this.novelId);
  final NovelRequest request = NovelRequest();

  RxList<NovelDetailVolume> volumes = RxList<NovelDetailVolume>();

  static const int _chapterPageSize = 100;
  int _chapterPage = 0;
  int totalChapterCount = 0;
  bool hasMoreChapters = false;
  final isLoadingMoreChapters = false.obs;
  final isSelectingAll = false.obs;
  Future<void>? _chapterPageRequest;

  String novelTitle = "";
  String novelCover = "";

  RxMap<int, RxSet<int>> selectIds = RxMap<int, RxSet<int>>();

  @override
  void onInit() {
    loadDetail();

    super.onInit();
  }

  /// 加载信息
  Future<void> loadDetail() async {
    if (loadding) return;
    try {
      loadding = true;
      pageLoadding.value = volumes.isEmpty;
      pageError.value = false;
      var result = await request.novelDetail(novelId: novelId);
      novelTitle = result.data.name;
      novelCover = result.data.cover;
      final chapterPage = await request.novelChapter(
        novelId: novelId,
        page: 1,
        pageSize: _chapterPageSize,
      );
      _chapterPage = chapterPage.page;
      totalChapterCount = chapterPage.total;
      hasMoreChapters = chapterPage.hasMore;
      var ls = chapterPage.volumes
          .map((e) => NovelDetailVolume.fromJson(e))
          .toList();
      selectIds.value = {};
      for (var item in ls) {
        selectIds.addAll({
          item.volumeId: RxSet<int>(),
        });
      }
      volumes.value = ls;
    } catch (e) {
      if (volumes.isEmpty) {
        pageError.value = true;
        errorMsg.value = e.toString();
      } else {
        SmartDialog.showToast("无法刷新章节目录:$e".ui);
      }
    } finally {
      loadding = false;
      pageLoadding.value = false;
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

  Future<void> _loadNextChapterPage() {
    final inFlight = _chapterPageRequest;
    if (inFlight != null) return inFlight;
    final request = _fetchNextChapterPage();
    final tracked = request.whenComplete(() => _chapterPageRequest = null);
    _chapterPageRequest = tracked;
    return tracked;
  }

  Future<void> _fetchNextChapterPage() async {
    final result = await request.novelChapter(
      novelId: novelId,
      page: _chapterPage + 1,
      pageSize: _chapterPageSize,
    );
    for (final pageVolume in result.volumes) {
      final existing = volumes.firstWhereOrNull(
        (volume) => volume.volumeId == pageVolume.volumeId,
      );
      if (existing == null) {
        final volume = NovelDetailVolume.fromJson(pageVolume);
        volumes.add(volume);
        selectIds[volume.volumeId] = <int>{}.obs;
      } else {
        existing.chapters.addAll(pageVolume.chapters.map(
          (chapter) => NovelDetailChapter.fromJson(
            chapter,
            pageVolume.volumeId,
            pageVolume.volumeName,
            pageVolume.volumeOrder,
          ),
        ));
      }
    }
    _chapterPage = result.page;
    totalChapterCount = result.total;
    hasMoreChapters = result.hasMore;
    volumes.refresh();
  }

  void selectItem(NovelDetailChapter item) {
    var chapterIds = selectIds[item.volumeId]!;
    if (chapterIds.contains(item.chapterId)) {
      chapterIds.remove(item.chapterId);
    } else {
      chapterIds.add(item.chapterId);
    }
  }

  Future<void> selectAll() async {
    if (isSelectingAll.value) return;
    isSelectingAll.value = hasMoreChapters;
    try {
      while (hasMoreChapters) {
        await _loadNextChapterPage();
      }
    } catch (e) {
      SmartDialog.showToast("无法读取更多章节:$e".ui);
      return;
    } finally {
      isSelectingAll.value = false;
    }
    for (var volume in volumes) {
      final downloaded = NovelDownloadService.instance.downloadIds;
      selectIds[volume.volumeId]!.addAll(
        volume.chapters
            .where((chapter) => !downloaded
                .contains("${novelId}_${volume.volumeId}_${chapter.chapterId}"))
            .map((chapter) => chapter.chapterId),
      );
    }
  }

  void cleanAll() {
    for (var volume in selectIds.values) {
      volume.clear();
    }
  }

  void toDownloadManage() {
    AppNavigator.toNovelDownloadManage(1);
  }

  void startDownload() {
    var chapterIds = <int>[];
    for (var item in selectIds.values) {
      chapterIds.addAll(item);
    }
    if (chapterIds.isEmpty) {
      SmartDialog.showToast("请选择需要下载的章节".ui);
      return;
    }
    for (var id in chapterIds) {
      //搜索章节
      NovelDetailVolume? volume;
      NovelDetailChapter? chapter;
      for (var item in volumes) {
        var chapterItem =
            item.chapters.firstWhereOrNull((y) => y.chapterId == id);
        if (chapterItem != null) {
          volume = item;
          chapter = chapterItem;
          break;
        }
      }
      if (volume == null || chapter == null) {
        continue;
      }
      NovelDownloadService.instance.addTask(
        novelId: novelId,
        chapterId: chapter.chapterId,
        chapterSort: chapter.chapterOrder,
        volumeName: volume.volumeName,
        novelTitle: novelTitle,
        novelCover: novelCover,
        chapterName: chapter.chapterName,
        isVip: false,
        volumeId: volume.volumeId,
        volumeOrder: volume.volumeOrder,
      );
    }
    cleanAll();
    SmartDialog.showToast("已添加到下载列表，下载过程中请保持APP在前台运行".ui);
  }
}
