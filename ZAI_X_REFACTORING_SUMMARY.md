# `zai_x` Flutter Client — 5-Phase Security, Stability & Architecture Refactoring Summary

## Phase 1: Security, Networking & Core Lifecycle
- **`lib/services/user_service.dart`**: Cleared `userAuthInfo = null`, `subscribedComicIds`, and `subscribedNovelIds` on `logout()` so `SubscribeNotifyScheduler` stops background Workmanager tasks and clears persisted tokens; deduplicated concurrent `errno == 99` login prompts via `_loginRequiredFuture`; fixed `updateNovelHistory()` to upload `page: index` instead of hardcoded `1`; auto-deleted `UserLoginController` after login dialog closes.
- **`lib/modules/user/login/user_login_controller.dart`**: Disposed `userNameController` and `passwordController` in `onClose()`.
- **`lib/requests/common/custom_interceptor.dart` & `lib/services/local_storage_service.dart`**: Gated HTTP/storage logs to `kDebugMode`, redacted sensitive keys (`kUserAuthInfo`) and headers/bodies, and added safe null/type checks.
- **`lib/requests/common/http_client.dart` & `api.dart`**: Fixed `postJson()` to check/return decoded `jsonMap` instead of `result.data as Map`, rethrew `DioExceptionType.cancel`, and made `Api.SERVER_ORIGIN` configurable via `--dart-define=WEBNOVEL_SERVER_URL`.
- **`lib/modules/common/webview/*`**: Restricted `Cookie` injection to trusted domains (`dmzj.com`, `idmzj.com`, `muwai.com`, `zaimanhua.com`) and moved loading indicator from `BottomAppBar` into `body`.
- **`lib/app/controller/base_controller.dart`, `dialog_utils.dart`, `utils.dart`**: Disposed `ScrollController`, `EasyRefreshController`, `TextEditingController`, and `PageController`; fixed `formatTimestampMS()` across month boundaries; added `Utils.safeImageFileName()`.

## Phase 2: Data Models & Serialization Integrity
- **`lib/models/json_utils.dart`**: Added shared null-safe JSON parsers (`asT`, `asInt`, `asNullableInt`, `asString`, `asNullableString`, `asBool`, `asJsonMap`, `asJsonList`).
- **`lib/models/comic/*` & `lib/models/novel/*`**: Removed unsafe `!` force-unwraps across model `fromJson` factories; fixed `ComicViewPointModel.toJson()` (`num.value` instead of `RxInt`); fixed `ComicDetailInfo.toString()`; removed reverse dependency on `ComicDownloadService` from `ComicChapterDetail.fromDownload()`; removed hard 6-item truncation in `NovelRecommendModel.fromJson`; aligned `fromJson`/`toJson` keys and preserved `synopsis`, `sha256`, `size`, and `lastUpdateTime`.

## Phase 3: Download Queues & Network Resource Cleanup
- **`lib/services/comic_download_service.dart` & `novel_download_service.dart`**: Fixed `networkChanged()` duplicate `mobile` event bug that triggered `switchToWiFi()` on cellular data; added `onClose()` to cancel `connectivitySubscription` and stop active tasks.
- **`lib/services/download_task/novel_downloader.dart` & `comic_downloader.dart`**: Wrapped `_downloadContent()` in `try/catch`, prevented duplicate `imageFiles` entries on resume, removed deleted task IDs from `NovelDownloadService.instance.downloadIds`, and closed per-task `Dio` instances.
- **`lib/services/subscribe_notify_service.dart` & `lib/requests/news_request.dart`**: Closed temporary `Dio` instances in `finally` and replaced unsafe `int.parse(userId)` with `_requireUid()`.

## Phase 4: UI Crash Prevention & Controller Disposal
- **`lib/widgets/refresh_until_widget.dart` & `comment_item_widget.dart`**: Disposed `AnimationController` with `mounted` checks; added `_resolveCommentImage()` to prevent `RangeError` on extensionless/full image URLs.
- **`lib/modules/novel/reader/*` & `lib/modules/comic/reader/*`**: Added `_layoutGeneration` + `mounted` guard after `compute(splitText)` in `NovelHorizontalReader`; disposed reader controllers/focus nodes; clamped vertical reader `Slider` progress; guarded `chapters.indexOf(chapter) < 0` in `ComicReaderController`; disposed `tucaoController` on comment sheet close.
- **`lib/modules/comic/home/recommend/comic_recommend_controller.dart`**: Checked `index == -1` before indexing `list[index]` and guarded `list.insert(1, ...)` when `list` is empty.
- **`lib/modules/user/*` & `lib/routes/app_pages.dart`**: Wired `SettingsPage` novel cache clear button to `controller.cleanNovelCache`; fixed `UserCommentView` reply count display; clamped `showDatePicker` initial date in `ProfileEditController`; disposed `TabController`s and scroll listeners; replaced raw `settings.arguments as int` with `_intArg()`.

## Phase 5: Reader Sheet Extraction & Automated Regression Tests (`flutter test`)
- **`lib/modules/comic/reader/widgets/comic_reader_sheets.dart` & `lib/modules/novel/reader/widgets/novel_reader_sheets.dart`**: Extracted modal bottom sheets and font dialogs out of `ComicReaderController` and `NovelReaderController` while preserving all public controller methods.
- **`test/*`**: Added regression tests (`models_regression_test.dart`, `utils_and_reader_test.dart`, `widgets_and_lifecycle_test.dart`) covering models, utilities, pagination, continuous chapter mapping, and widget/controller disposal.
