import 'package:zai_x/services/local_storage_service.dart';
import 'package:dio/dio.dart';
import 'dart:async';
import 'package:universal_io/io.dart';
import 'package:zai_x/app/platform_info.dart';

import 'package:battery_plus/battery_plus.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zai_x/app/app_constant.dart';
import 'package:zai_x/app/app_error.dart';
import 'package:zai_x/models/db/download_status.dart';
import 'package:zai_x/models/db/novel_download_info.dart';
import 'package:zai_x/services/app_settings_service.dart';
import 'package:zai_x/app/controller/base_controller.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:zai_x/app/log.dart';
import 'package:zai_x/models/novel/novel_detail_model.dart';
import 'package:zai_x/models/novel/volume_detail_model.dart';
import 'package:zai_x/modules/novel/reader/novel_content_formatter.dart';
import 'package:zai_x/requests/novel_request.dart';
import 'package:zai_x/services/db_service.dart';
import 'package:zai_x/services/novel_download_service.dart';
import 'package:zai_x/services/reader_volume_key_service.dart';
import 'package:zai_x/services/reading_stats_service.dart';
import 'package:zai_x/services/user_service.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'widgets/novel_reader_sheets.dart';
import 'package:html_unescape/html_unescape.dart';

// ignore: depend_on_referenced_packages
import 'package:path/path.dart' as p;
import 'package:zai_x/app/i18n.dart';

class NovelReaderController extends BaseController {
  final int novelId;
  final String novelTitle;
  final String novelCover;
  final List<NovelDetailChapter> chapters;
  int _firstChapterPage;
  int _lastChapterPage;
  bool hasPreviousChapterPage;
  bool hasNextChapterPage;
  static const int _chapterPageSize = 50;
  final FocusNode focusNode = FocusNode();
  NovelDetailChapter chapter;
  NovelReaderController({
    required this.novelId,
    required this.novelTitle,
    required this.novelCover,
    required this.chapters,
    required this.chapter,
    int firstChapterPage = 1,
    int lastChapterPage = 1,
    this.hasPreviousChapterPage = false,
    this.hasNextChapterPage = false,
  })  : _firstChapterPage = firstChapterPage,
        _lastChapterPage = lastChapterPage {
    final initialIndex = chapters.indexOf(chapter);
    chapterIndex.value = initialIndex < 0 ? 0 : initialIndex;
    chapterTitle.value = chapter.chapterName;
  }

  /// 当前章节索引
  var chapterIndex = 0.obs;

  /// 当前页面
  var currentIndex = 0.obs;

  /// 最大页面
  var maxPage = 0.obs;

  /// 阅读进度，百分比
  var progress = 0.0.obs;

  final AppSettingsService settings = AppSettingsService.instance;
  final NovelRequest request = NovelRequest();

  final PageController pageController = PageController();
  final ScrollController scrollController = ScrollController();

  /// 连接信息监听
  StreamSubscription<List<ConnectivityResult>>? connectivitySubscription;

  /// 电量信息监听
  StreamSubscription<BatteryState>? batterySubscription;

  /// 连接类型
  Rx<ConnectivityResult> connectivityType =
      Rx<ConnectivityResult>(ConnectivityResult.other);

  /// 电量信息
  Rx<int> batteryLevel = 0.obs;

  /// 显示电量
  RxBool showBattery = true.obs;

  /// 文本内容
  var content = "".obs;

  /// Reactive chapter title (updates immediately when SSE emits a translation).
  var chapterTitle = "".obs;

  /// 结构化段落列表（支持 SSE 实时流式展示与长按校对）
  final RxList<NovelParagraphItem> paragraphs = <NovelParagraphItem>[].obs;

  /// 是否正在接收 AI 实时翻译流
  final RxBool isStreaming = false.obs;

  CancelToken? _streamCancelToken;

  /// 是否是图片
  var isPicture = false.obs;

  /// Reader is fetching an adjacent TOC page before loading its chapter body.
  final loadingChapterList = false.obs;

  /// 是否为本地缓存
  var isLocal = false;

  /// 图片列表
  RxList<String> pictures = RxList<String>();

  var contentLength = 0;
  int _restoreIndex = 0;

  /// Prevents stale async chapter loads from overwriting a newer chapter.
  int _loadGeneration = 0;

  /// 是否显示控制器
  var showControls = false.obs;

  /// 阅读方向
  var direction = 0.obs;

  /// 左手模式
  bool get leftHandMode => settings.novelReaderLeftHandMode.value;

  /// 翻页动画
  bool get pageAnimation => settings.novelReaderPageAnimation.value;

  @override
  void onInit() {
    initConnectivity();
    initBattery();
    direction.value = settings.novelReaderDirection.value;

    scrollController.addListener(listenVertical);
    setFull();
    ReaderVolumeKeyService.instance.start(
      enabled: settings.readerVolumeKeyTurnPage.value,
      onVolumeUp: forwardPageByInput,
      onVolumeDown: nextPageByInput,
    );

    if (settings.readerKeepScreenOn.value) {
      WakelockPlus.enable().catchError((e) => Log.logPrint(e));
    }
    settings.applyReaderBrightness();
    loadContent();
    super.onInit();
  }

  /// 初始化电池信息
  void initBattery() async {
    try {
      //没有电池的Mac似乎会闪退,暂时屏蔽Mac
      //https://github.com/xiaoyaocz/zai_x/discussions/146
      if (AppPlatformInfo.isMacOS) {
        showBattery.value = false;
        return;
      }
      var battery = Battery();
      batterySubscription =
          battery.onBatteryStateChanged.listen((BatteryState state) async {
        try {
          var level = await battery.batteryLevel;
          batteryLevel.value = level;
          showBattery.value = true;
        } catch (e) {
          showBattery.value = false;
        }
      });
      batteryLevel.value = await battery.batteryLevel;
      showBattery.value = true;
    } catch (e) {
      showBattery.value = false;
    }
  }

  /// 初始化连接状态
  void initConnectivity() async {
    var connectivity = Connectivity();
    connectivitySubscription =
        connectivity.onConnectivityChanged.listen((results) {
      final result = _pickConnectivityType(results);
      //提醒
      if (connectivityType.value != result &&
          result == ConnectivityResult.mobile) {
        SmartDialog.showToast("您已切换至数据网络，请注意流量消耗".ui);
      }
      connectivityType.value = result;
    });
    connectivityType.value =
        _pickConnectivityType(await connectivity.checkConnectivity());
  }

  ConnectivityResult _pickConnectivityType(List<ConnectivityResult> results) {
    for (final result in results) {
      if (result != ConnectivityResult.none) {
        return result;
      }
    }
    return ConnectivityResult.none;
  }

  /// 监听竖向模式时滚动百分比
  void listenVertical() {
    if (scrollController.position.maxScrollExtent > 0) {
      progress.value = scrollController.position.pixels /
          scrollController.position.maxScrollExtent;
    }
  }

  @override
  void onClose() {
    _loadGeneration++;
    _streamCancelToken?.cancel('reader_closed');
    WakelockPlus.disable().catchError((e) => Log.logPrint(e));
    settings.restoreSystemBrightness();
    scrollController.removeListener(listenVertical);
    connectivitySubscription?.cancel();
    batterySubscription?.cancel();
    ReaderVolumeKeyService.instance.stop();
    exitFull();
    uploadHistory();
    _saveReadingTime();
    focusNode.dispose();
    pageController.dispose();
    scrollController.dispose();
    super.onClose();
  }

  /// 同一话在同一次阅读里只算一次
  final Set<int> _countedChapters = {};

  /// 这次进阅读器的时间点，用来累计阅读时长
  final DateTime _openedAt = DateTime.now();

  void _countChapterRead() {
    if (!_countedChapters.add(chapter.chapterId)) {
      return;
    }
    ReadingStatsService.recordChapter(AppConstant.kTypeNovel);
  }

  void _saveReadingTime() {
    var seconds = DateTime.now().difference(_openedAt).inSeconds;
    ReadingStatsService.recordSeconds(seconds);
    UserService.instance.claimTasksSoon();
  }

  /// 加载内容（离线 -> 短期缓存 -> SSE 实时流式翻译 -> 兜底纯文本接口）
  Future loadContent() async {
    final generation = ++_loadGeneration;
    _streamCancelToken?.cancel('chapter_switched');
    final cancelToken = CancelToken();
    _streamCancelToken = cancelToken;

    try {
      pageLoadding.value = true;
      pageError.value = false;
      isStreaming.value = false;
      content.value = "";
      paragraphs.clear();
      currentIndex.value = 0;
      maxPage.value = 0;
      progress.value = 0.0;
      isLocal = false;
      isPicture.value = false;
      pictures.clear();
      final targetChapter = chapters[chapterIndex.value];
      chapter = targetChapter;
      chapterTitle.value = targetChapter.chapterName;
      _restoreIndex = _historyIndexForCurrentChapter();

      // 1. 查询离线下载
      var localInfo = NovelDownloadService.instance.box.get(
          "${novelId}_${targetChapter.volumeId}_${targetChapter.chapterId}");
      if (localInfo != null && localInfo.status == DownloadStatus.complete) {
        return await loadFromLocal(localInfo, generation: generation);
      }

      // 2. 查询本地短期缓存
      final cachedText = await LocalStorageService.instance.getNovelContent(
        volumeId: targetChapter.volumeId,
        chapterId: targetChapter.chapterId,
      );
      if (isClosed || generation != _loadGeneration) return;

      String text;
      if (cachedText != null && cachedText.trim().isNotEmpty) {
        text = cachedText;
        _syncParagraphsFromPlainText(text);
      } else {
        // 3. 尝试 SSE 实时流式翻译（约 1.5s 出首段）
        final streamedText = await _tryStreamChapterContent(
          targetChapter: targetChapter,
          generation: generation,
          cancelToken: cancelToken,
        );
        if (isClosed || generation != _loadGeneration) return;
        if (streamedText != null) {
          contentLength = streamedText.length;
          if (scrollController.hasClients) {
            scrollController.jumpTo(0);
            progress.value = 0.0;
          }
          _countChapterRead();
          preloadContent();
          uploadHistory();
          restoreHistoryPosition();
          return;
        }

        // 4. 兜底回退到纯文本接口
        text = await request.novelContent(
          volumeId: targetChapter.volumeId,
          chapterId: targetChapter.chapterId,
          cancel: cancelToken,
        );
        if (isClosed || generation != _loadGeneration) return;
        _syncParagraphsFromPlainText(text);
      }

      contentLength = text.length;

      var subStr = text.substring(0, text.length < 200 ? text.length : 200);
      //检查是否是插画
      if (subStr.contains(RegExp('<img.*?>'))) {
        List<String> imgs = [];
        for (var item
            in RegExp(r'<img.*?src=[' '""](.*?)[' '""].*?>').allMatches(text)) {
          var src = item.group(1);
          if (src != null && src.isNotEmpty) {
            imgs.add(src);
          }
        }
        isPicture.value = true;

        pictures.value = imgs;

        content.value = text;
        maxPage.value = pictures.length;

        SmartDialog.showToast("双击插画可放大、保存哦~".ui);
      } else {
        isPicture.value = false;

        text = HtmlUnescape()
            .convert(text)
            .replaceAll("<br/>", "\n")
            .replaceAll('<br />', "\n");
        content.value = NovelContentFormatter.format(text);
      }
      if (scrollController.hasClients) {
        scrollController.jumpTo(0);
        progress.value = 0.0;
      }
      _countChapterRead();
      preloadContent();
      uploadHistory();
      restoreHistoryPosition();
    } catch (e) {
      if (isClosed || generation != _loadGeneration) return;
      pageError.value = true;
      errorMsg.value = e.toString();
    } finally {
      if (!isClosed && generation == _loadGeneration) {
        pageLoadding.value = false;
      }
    }
  }

  Future loadFromLocal(NovelDownloadInfo local, {int? generation}) async {
    final activeGeneration = generation ?? ++_loadGeneration;
    try {
      isLocal = true;
      var file = File(p.join(NovelDownloadService.instance.savePath,
          local.taskId, local.fileName));

      var text = await file.readAsString();
      if (isClosed || activeGeneration != _loadGeneration) return;
      contentLength = text.length;

      //检查是否是插画
      if (local.isImage) {
        List<String> imgs = local.imageFiles
            .map((e) =>
                p.join(NovelDownloadService.instance.savePath, local.taskId, e))
            .toList();

        isPicture.value = true;

        pictures.value = imgs;

        content.value = text;
        maxPage.value = pictures.length;

        SmartDialog.showToast("双击插画可放大、保存哦~".ui);
      } else {
        isPicture.value = false;

        text = HtmlUnescape()
            .convert(text)
            .replaceAll("<br/>", "\n")
            .replaceAll('<br />', "\n");
        _syncParagraphsFromPlainText(text);
        content.value = NovelContentFormatter.format(text);
      }
      if (scrollController.hasClients) {
        scrollController.jumpTo(0);
        progress.value = 0.0;
      }
      _countChapterRead();
      preloadContent();
      uploadHistory();
      restoreHistoryPosition();
    } catch (e) {
      if (isClosed || activeGeneration != _loadGeneration) return;
      pageError.value = true;
      errorMsg.value = e.toString();
    } finally {
      if (!isClosed && activeGeneration == _loadGeneration) {
        pageLoadding.value = false;
      }
    }
  }

  /// 预加载下一话
  /// webnovel-server v1.5+ already prefetches +2 upcoming chapters asynchronously
  /// via its durable MongoDB queue on every chapter read. Avoid firing a duplicate
  /// blocking HTTP request from the client that consumes the 8 req/min rate limit.
  void preloadContent() {
    // No-op: handled server-side by webnovel-server +2 prefetch queue.
  }

  /// 上传历史记录
  void uploadHistory() {
    var chapter = chapters[chapterIndex.value];
    var ratio = currentProgressRatio();
    var index = (ratio * 10000).round();
    UserService.instance.updateNovelHistory(
      novelId: novelId,
      chapterId: chapter.chapterId,
      index: index,
      total: contentLength,
      novelCover: novelCover,
      novelName: novelTitle,
      chapterName: chapter.chapterName,
      volumeId: chapter.volumeId,
      volumeName: chapter.volumeName,
    );
  }

  Future<NovelChapterPage> _chapterPageAt(int page) {
    return request.novelChapter(
      novelId: novelId,
      page: page,
      pageSize: _chapterPageSize,
    );
  }

  List<NovelDetailChapter> _chaptersFromPage(NovelChapterPage page) =>
      page.volumes
          .expand((volume) =>
              volume.chapters.map((chapter) => NovelDetailChapter.fromJson(
                    chapter,
                    volume.volumeId,
                    volume.volumeName,
                    volume.volumeOrder,
                  )))
          .toList();

  /// 下一章；只在到达已载入目录末尾时请求下一页目录。
  Future<void> nextChapter() async {
    if (pageLoadding.value) return;
    if (chapterIndex.value == chapters.length - 1) {
      if (!hasNextChapterPage) {
        SmartDialog.showToast("后面没有了".ui);
        return;
      }
      uploadHistory();
      pageLoadding.value = true;
      loadingChapterList.value = true;
      try {
        final nextPage = _lastChapterPage + 1;
        final chapterPage = await _chapterPageAt(nextPage);
        final nextChapters = _chaptersFromPage(chapterPage);
        if (nextChapters.isEmpty) {
          hasNextChapterPage = false;
          loadingChapterList.value = false;
          pageLoadding.value = false;
          SmartDialog.showToast("后面没有了".ui);
          return;
        }
        chapters.addAll(nextChapters);
        _lastChapterPage = nextPage;
        hasNextChapterPage = chapterPage.hasMore;
        chapterIndex.value += 1;
        loadingChapterList.value = false;
        await loadContent();
      } catch (e) {
        loadingChapterList.value = false;
        pageLoadding.value = false;
        SmartDialog.showToast("无法加载下一页章节目录:$e".ui);
      }
      return;
    }

    uploadHistory();
    chapterIndex.value += 1;
    await loadContent();
  }

  /// 上一章
  Future<void> forwardChapter() async {
    if (pageLoadding.value) return;
    if (chapterIndex.value == 0) {
      if (!hasPreviousChapterPage) {
        SmartDialog.showToast("前面没有了".ui);
        return;
      }
      uploadHistory();
      pageLoadding.value = true;
      loadingChapterList.value = true;
      try {
        final previousPage = _firstChapterPage - 1;
        final chapterPage = await _chapterPageAt(previousPage);
        final previousChapters = _chaptersFromPage(chapterPage);
        if (previousChapters.isEmpty) {
          hasPreviousChapterPage = false;
          loadingChapterList.value = false;
          pageLoadding.value = false;
          SmartDialog.showToast("前面没有了".ui);
          return;
        }
        chapters.insertAll(0, previousChapters);
        _firstChapterPage = previousPage;
        hasPreviousChapterPage = previousPage > 1;
        chapterIndex.value = previousChapters.length - 1;
        loadingChapterList.value = false;
        await loadContent();
      } catch (e) {
        loadingChapterList.value = false;
        pageLoadding.value = false;
        SmartDialog.showToast("无法加载上一页章节目录:$e".ui);
      }
      return;
    }

    uploadHistory();
    chapterIndex.value -= 1;
    await loadContent();
  }

  /// 下一页
  void nextPage() {
    if (direction.value == ReaderDirection.kUpToDown) {
      return;
    }
    var value = currentIndex.value;
    var max = maxPage.value;
    if (value >= max - 1) {
      nextChapter();
    } else {
      jumpToPage(value + 1, anime: true);
    }
  }

  /// 上一页
  void forwardPage() {
    if (direction.value == ReaderDirection.kUpToDown) {
      return;
    }
    var value = currentIndex.value;

    if (value == 0) {
      forwardChapter();
    } else {
      jumpToPage(value - 1, anime: true);
    }
  }

  /// 跳转页数
  void jumpToPage(int page, {bool anime = false}) {
    //竖向
    if (direction.value == ReaderDirection.kUpToDown) {
      final viewportHeight = scrollController.position.viewportDimension;
      scrollController.jumpTo(viewportHeight * page);
    } else {
      anime && pageAnimation
          ? pageController.animateToPage(page,
              duration: const Duration(milliseconds: 200), curve: Curves.linear)
          : pageController.jumpToPage(page);
    }
  }

  /// 显示设置
  void showSettings() => NovelReaderSheets.showSettings(this);

  void setDirection(int value) {
    settings.setNovelReaderDirection(value);
    direction.value = value;
  }

  void showFontDialog() => NovelReaderSheets.showFontDialog(this);

  /// 显示目录
  void showMenu() => NovelReaderSheets.showMenu(this);

  /// 设置显示/隐藏控制按钮
  void setShowControls() {
    if (settings.novelReaderFullScreen.value) {
      if (showControls.value) {
        setFull();
      } else {
        setFullEdge();
      }
    }
    Future.delayed(const Duration(milliseconds: 100), () {
      if (isClosed) return;
      showControls.value = !showControls.value;
    });
  }

  /// 进入全屏
  void setFull() {
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: [],
    );
  }

  /// 进入全屏edgeToEdge模式
  void setFullEdge() {
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.edgeToEdge,
      overlays: SystemUiOverlay.values,
    );
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.light,
    ));
  }

  /// 退出全屏
  void exitFull() {
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: SystemUiOverlay.values,
    );
  }

  int _historyIndexForCurrentChapter() {
    var history = DBService.instance.getNovelHistory(novelId);
    if (history == null || history.chapterId != chapter.chapterId) {
      return 0;
    }
    return history.index;
  }

  double currentProgressRatio() {
    if (direction.value == ReaderDirection.kUpToDown) {
      if (scrollController.hasClients &&
          scrollController.position.maxScrollExtent > 0) {
        return (scrollController.position.pixels /
                scrollController.position.maxScrollExtent)
            .clamp(0.0, 1.0);
      }
      return progress.value.clamp(0.0, 1.0);
    }

    var max = maxPage.value;
    if (max <= 1) {
      return 0.0;
    }
    return (currentIndex.value / (max - 1)).clamp(0.0, 1.0);
  }

  void restoreHistoryPosition() {
    if (_restoreIndex <= 0) {
      return;
    }
    var ratio = (_restoreIndex / 10000).clamp(0.0, 1.0);
    if (ratio <= 0) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _tryRestoreByRatio(ratio, retry: 0);
    });
  }

  void _tryRestoreByRatio(double ratio, {required int retry}) {
    if (isClosed) return;
    if (direction.value == ReaderDirection.kUpToDown) {
      if (!scrollController.hasClients) {
        if (retry < 10) {
          Future.delayed(
            const Duration(milliseconds: 80),
            () => _tryRestoreByRatio(ratio, retry: retry + 1),
          );
        }
        return;
      }
      var maxExtent = scrollController.position.maxScrollExtent;
      if (maxExtent > 0) {
        scrollController.jumpTo(maxExtent * ratio);
      }
      return;
    }

    if (!pageController.hasClients) {
      if (retry < 10) {
        Future.delayed(
          const Duration(milliseconds: 80),
          () => _tryRestoreByRatio(ratio, retry: retry + 1),
        );
      }
      return;
    }

    var max = maxPage.value;
    if (max <= 0 && pageController.position.viewportDimension > 0) {
      max = (pageController.position.maxScrollExtent /
                  pageController.position.viewportDimension)
              .round() +
          1;
    }
    if (max <= 0) {
      if (retry < 10) {
        Future.delayed(
          const Duration(milliseconds: 80),
          () => _tryRestoreByRatio(ratio, retry: retry + 1),
        );
      }
      return;
    }
    var target = ((max - 1) * ratio).round().clamp(0, max - 1);
    jumpToPage(target);
    currentIndex.value = target;
  }

  /// 阅读器自己消化的翻页键
  static bool isTurnPageKey(LogicalKeyboardKey key) =>
      key == LogicalKeyboardKey.arrowLeft ||
      key == LogicalKeyboardKey.arrowRight ||
      key == LogicalKeyboardKey.pageUp ||
      key == LogicalKeyboardKey.pageDown;

  /// 上下滚动模式下翻一屏
  void scrollScreen({required bool forward}) {
    if (!scrollController.hasClients) {
      return;
    }
    final position = scrollController.position;
    final delta = position.viewportDimension * 0.9;
    final target = (position.pixels + (forward ? delta : -delta))
        .clamp(0.0, position.maxScrollExtent);
    pageAnimation
        ? scrollController.animateTo(
            target,
            duration: const Duration(milliseconds: 200),
            curve: Curves.linear,
          )
        : scrollController.jumpTo(target);
  }

  void keyDown(LogicalKeyboardKey key) {
    if (isTurnPageKey(key) && direction.value == ReaderDirection.kUpToDown) {
      // 上下滚动模式下左右键改成翻一屏
      scrollScreen(
        forward: key == LogicalKeyboardKey.arrowRight ||
            key == LogicalKeyboardKey.pageDown,
      );
      return;
    }
    if (key == LogicalKeyboardKey.arrowLeft ||
        key == LogicalKeyboardKey.pageUp ||
        (!AppPlatformInfo.isAndroid &&
            settings.readerVolumeKeyTurnPage.value &&
            key == LogicalKeyboardKey.audioVolumeUp)) {
      forwardPageByInput();
    } else if (key == LogicalKeyboardKey.arrowRight ||
        key == LogicalKeyboardKey.pageDown ||
        (!AppPlatformInfo.isAndroid &&
            settings.readerVolumeKeyTurnPage.value &&
            key == LogicalKeyboardKey.audioVolumeDown)) {
      nextPageByInput();
    }
  }

  void forwardPageByInput() {
    if (leftHandMode) {
      nextPage();
    } else {
      forwardPage();
    }
  }

  void nextPageByInput() {
    if (leftHandMode) {
      forwardPage();
    } else {
      nextPage();
    }
  }

  void _syncParagraphsFromPlainText(String rawText) {
    final cleaned = rawText
        .replaceAll('\r\n', '\n')
        .split(RegExp(r'\n\s*\n'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    paragraphs.assignAll([
      for (var i = 0; i < cleaned.length; i++)
        NovelParagraphItem(seqIndex: i + 1, textVi: cleaned[i]),
    ]);
  }

  String _composeParagraphsForDisplay() {
    final sorted = [...paragraphs]
      ..sort((a, b) => a.seqIndex.compareTo(b.seqIndex));
    return sorted.map((p) => "　　${p.textVi}").join("\n\n");
  }

  /// Connects to `GET /app/v1/novel/stream/chapter` and streams paragraphs in real time.
  /// Returns full text on success, or `null` if SSE fails before any paragraph arrives.
  Future<String?> _tryStreamChapterContent({
    required NovelDetailChapter targetChapter,
    required int generation,
    required CancelToken cancelToken,
  }) async {
    final bySeq = <int, NovelParagraphItem>{};
    bool receivedAnyParagraph = false;
    int pendingFlushCount = 0;
    DateTime lastContentFlush = DateTime.fromMillisecondsSinceEpoch(0);

    void flushDisplayContent({bool force = false}) {
      final now = DateTime.now();
      if (!force &&
          pendingFlushCount < 3 &&
          now.difference(lastContentFlush).inMilliseconds < 350) {
        return;
      }
      final ordered = bySeq.values.toList()
        ..sort((a, b) => a.seqIndex.compareTo(b.seqIndex));
      paragraphs.assignAll(ordered);
      isPicture.value = false;
      content.value = _composeParagraphsForDisplay();
      pendingFlushCount = 0;
      lastContentFlush = now;
    }

    try {
      isStreaming.value = true;
      await for (final ev in request.streamNovelChapter(
        volumeId: targetChapter.volumeId,
        chapterId: targetChapter.chapterId,
        cancel: cancelToken,
      )) {
        if (isClosed || generation != _loadGeneration) return null;

        if (ev.type == 'title_translated' &&
            ev.titleVi != null &&
            ev.titleVi!.trim().isNotEmpty) {
          final newTitle = ev.titleVi!.trim();
          targetChapter.chapterName = newTitle;
          chapterTitle.value = newTitle;
        } else if (ev.type == 'paragraph_translated' &&
            ev.seqIndex != null &&
            ev.textVi != null &&
            ev.textVi!.trim().isNotEmpty) {
          bySeq[ev.seqIndex!] = NovelParagraphItem(
            seqIndex: ev.seqIndex!,
            textVi: ev.textVi!.trim(),
            isHumanLocked: ev.isHumanLocked,
          );
          pendingFlushCount++;

          if (!receivedAnyParagraph) {
            receivedAnyParagraph = true;
            flushDisplayContent(force: true);
            pageLoadding.value = false;
          } else {
            flushDisplayContent();
          }
        } else if (ev.type == 'done') {
          if (receivedAnyParagraph) flushDisplayContent(force: true);
          break;
        } else if (ev.type == 'error') {
          if (!receivedAnyParagraph) return null;
          flushDisplayContent(force: true);
          SmartDialog.showToast(ev.message ?? "Dịch chương gặp gián đoạn");
          break;
        }
      }

      if (!receivedAnyParagraph) return null;
      flushDisplayContent(force: true);
      final plainText = paragraphs.map((p) => p.textVi).join('\n\n');
      await LocalStorageService.instance.saveNovelContent(
        volumeId: targetChapter.volumeId,
        chapterId: targetChapter.chapterId,
        content: plainText,
      );
      return plainText;
    } catch (e) {
      if (cancelToken.isCancelled) rethrow;
      if (e is DioException && e.response?.statusCode == 429) {
        throw AppError(
          "Thao tác quá nhanh, vui lòng thử lại sau ít phút",
          code: 429,
        );
      }
      Log.logPrint("[NovelSSE] Fallback to plain-text due to: $e");
      if (receivedAnyParagraph) flushDisplayContent(force: true);
      return receivedAnyParagraph
          ? paragraphs.map((p) => p.textVi).join('\n\n')
          : null;
    } finally {
      if (!isClosed && generation == _loadGeneration) {
        isStreaming.value = false;
      }
    }
  }

  /// Submits human-in-the-loop correction/feedback for a paragraph and updates UI immediately.
  Future<void> submitParagraphFeedback({
    required int seqIndex,
    required int rating,
    required String issueType,
    String? correctedVi,
  }) async {
    await request.submitParagraphFeedback(
      volumeId: chapter.volumeId,
      chapterId: chapter.chapterId,
      seqIndex: seqIndex,
      rating: rating,
      issueType: issueType,
      correctedVi: correctedVi,
    );

    final trimmed = correctedVi?.trim();
    if (trimmed != null && trimmed.isNotEmpty) {
      final idx = paragraphs.indexWhere((p) => p.seqIndex == seqIndex);
      if (idx != -1) {
        paragraphs[idx] = NovelParagraphItem(
          seqIndex: seqIndex,
          textVi: trimmed,
          isHumanLocked: true,
        );
        paragraphs.refresh();
        content.value = _composeParagraphsForDisplay();
        await LocalStorageService.instance.saveNovelContent(
          volumeId: chapter.volumeId,
          chapterId: chapter.chapterId,
          content: paragraphs.map((p) => p.textVi).join('\n\n'),
        );
      }
    }
  }
}

class NovelParagraphItem {
  final int seqIndex;
  final String textVi;
  final bool isHumanLocked;

  const NovelParagraphItem({
    required this.seqIndex,
    required this.textVi,
    this.isHumanLocked = false,
  });
}
