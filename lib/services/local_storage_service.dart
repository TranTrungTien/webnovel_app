import 'package:zai_x/app/log.dart';
import 'package:flutter/foundation.dart' show kDebugMode, kIsWeb;
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import 'package:universal_io/io.dart';
// ignore: depend_on_referenced_packages
import 'package:path/path.dart' as p;

class LocalStorageService extends GetxService {
  static LocalStorageService get instance => Get.find<LocalStorageService>();

  static bool kDebug = false;

  static const String kThemeMode = "ThemeMode";
  static const String kAppLanguage = "AppLanguage";
  static const String kFirstRun = "FirstRun";
  static const String kUserAuthInfo = "UserAuthInfo";
  static const String kComicReaderDirection = "ComicReaderDirection";
  static const String kComicReaderFullScreen = "ComicReaderFullScreen";
  static const String kComicReaderShowStatus = "ComicReaderShowStatus";
  static const String kComicReaderShowViewPoint = "ComicReaderShowViewPoint";
  static const String kComicReaderOldViewPoint = "ComicReaderOldViewPoint";
  static const String kNovelReaderDirection = "NovelReaderDirection";
  static const String kNovelReaderFontSize = "NovelReaderFontSize";
  static const String kNovelReaderFontPath = "NovelReaderFontPath";
  static const String kNovelReaderFontPaths = "NovelReaderFontPaths";
  static const String kNovelReaderLineSpacing = "NovelReaderLineSpacing";
  static const String kNovelReaderTheme = "NovelReaderTheme";
  static const String kNovelReaderShowStatus = "NovelReaderShowStatus";
  static const String kNovelReaderFullScreen = "NovelReaderFullScreen";
  static const String kDownloadAllowCellular = "DownloadAllowCellular";
  static const String kDownloadNovelTaskCount = "DownloadNovelTaskCount";
  static const String kDownloadComicTaskCount = "DownloadComicTaskCount";
  static const String kComicSearchUseWebApi = "ComicSearchUseWebApi";
  static const String kUseSystemFontSize = "UseSystemFontSize";
  static const String kComicReaderLeftHandMode = "ComicReaderLeftHandMode";
  static const String kNovelReaderLeftHandMode = "NovelReaderLeftHandMode";
  static const String kComicReaderHD = "ComicReaderHD";
  static const String kComicReaderPageAnimation = "ComicReaderPageAnimation";
  static const String kComicReaderTapZone = "ComicReaderTapZone";
  static const String kComicReaderDualPage = "ComicReaderDualPage";
  static const String kComicReaderDualPageCover = "ComicReaderDualPageCover";
  static const String kComicReaderVerticalWidthMode =
      "ComicReaderVerticalWidthMode";
  static const String kComicReaderVerticalWidthPercent =
      "ComicReaderVerticalWidthPercent";
  static const String kComicReaderContinuous = "ComicReaderContinuous";
  static const String kSubscribeNotify = "SubscribeNotify";
  static const String kSubscribeNotifyHours = "SubscribeNotifyHours";
  static const String kSignInNotify = "SignInNotify";
  static const String kSignInNotifyDate = "SignInNotifyDate";
  static const String kSubscribeSort = "SubscribeSort";
  static const String kSubscribeSortDefaultV2 = "SubscribeSortDefaultV2";
  static const String kReaderKeepScreenOn = "ReaderKeepScreenOn";
  static const String kReaderBrightness = "ReaderBrightness";
  static const String kNovelReaderPageAnimation = "NovelReaderPageAnimation";
  static const String kNewsFontSize = "NewsFontSize";
  static const String kCollectHideComic = "CollectHideComic";
  static const String kReaderVolumeKeyTurnPage = "ReaderVolumeKeyTurnPage";
  static const String kEInkMode = "EInkMode";
  static const String kComicSearchHistory = "ComicSearchHistory";
  static const String kNovelSearchHistory = "NovelSearchHistory";
  static const String kAutoClaimTask = "AutoClaimTask";
  static const String kAiSearchEnabled = "AiSearchEnabled";
  static const String kAiSearchQuota = "AiSearchQuota";
  static const String kAiExamQuota = "AiExamQuota";
  static const String kAiExamReviewFirst = "AiExamReviewFirst";
  static const String kComicAiSearchHistory = "ComicAiSearchHistory";
  static const String kNovelAiSearchHistory = "NovelAiSearchHistory";

  static const Set<dynamic> _sensitiveKeys = {kUserAuthInfo};

  late Box settingsBox;
  Future init() async {
    final path = kIsWeb ? null : (await getApplicationSupportDirectory()).path;
    settingsBox = await Hive.openBox(
      "LocalStorage",
      path: path,
    );
  }

  T getValue<T>(dynamic key, T defaultValue) {
    final raw = settingsBox.get(key, defaultValue: defaultValue);
    final value = raw is T ? raw : defaultValue;
    if (kDebugMode && !_sensitiveKeys.contains(key)) {
      Log.d("Get LocalStorage：$key");
    }
    return value;
  }

  Future setValue<T>(dynamic key, T value) async {
    if (kDebugMode && !_sensitiveKeys.contains(key)) {
      Log.d("Set LocalStorage：$key");
    }
    return await settingsBox.put(key, value);
  }

  Future removeValue<T>(dynamic key) async {
    if (kDebugMode) {
      Log.d("Remove LocalStorage：$key");
    }
    return await settingsBox.delete(key);
  }

  bool get isFirst => getValue("First", true);

  void setNoFirst() {
    setValue("First", false);
  }

  Future<Directory> getNovelCacheDirectory() async {
    var dir = await getApplicationSupportDirectory();
    var novelDir = Directory(p.join(dir.path, "novel_cache"));
    if (!await novelDir.exists()) {
      novelDir = await novelDir.create();
    }
    return novelDir;
  }

  Future saveNovelContent({
    required int volumeId,
    required int chapterId,
    required String content,
  }) async {
    if (kIsWeb) return;
    try {
      var novelDir = await getNovelCacheDirectory();
      var fileName = p.join(novelDir.path, "${volumeId}_${chapterId}_p2.txt");
      var file = File(fileName);
      await file.writeAsString(content);
    } catch (e) {
      Log.logPrint(e);
    }
  }

  Future<String?> getNovelContent(
      {required int volumeId, required int chapterId}) async {
    if (kIsWeb) return null;
    try {
      var novelDir = await getNovelCacheDirectory();
      var fileName = p.join(novelDir.path, "${volumeId}_${chapterId}_p2.txt");
      var file = File(fileName);

      if (await file.exists()) {
        var content = await file.readAsString();
        return content;
      }
      return null;
    } catch (e) {
      Log.logPrint(e);
      return null;
    }
  }

  /// Returns a legacy unversioned cache for offline fallback during migration.
  Future<String?> getLegacyNovelContent(
      {required int volumeId, required int chapterId}) async {
    if (kIsWeb) return null;
    try {
      final novelDir = await getNovelCacheDirectory();
      final file = File(p.join(novelDir.path, "${volumeId}_$chapterId.txt"));
      return await file.exists() ? file.readAsString() : null;
    } catch (e) {
      Log.logPrint(e);
      return null;
    }
  }

  Future<int> getNovelCacheSize() async {
    if (kIsWeb) return 0;
    var novelDir = await getNovelCacheDirectory();
    var size = 0;
    await for (var item in novelDir.list()) {
      size += item.statSync().size;
    }
    return size;
  }

  Future<bool> cleanNovelCacheSize() async {
    if (kIsWeb) return true;
    try {
      var novelDir = await getNovelCacheDirectory();
      if (await novelDir.exists()) {
        await novelDir.delete(recursive: true);
      }
      return true;
    } catch (e) {
      Log.logPrint(e);
      return false;
    }
  }
}
