import 'package:flutter/material.dart';
import 'package:zai_x/modules/comic/author_detail/author_detail_page.dart';
import 'package:zai_x/modules/comic/category_detail/category_detail_page.dart';
import 'package:zai_x/modules/comic/detail/comic_detail_page.dart';
import 'package:zai_x/modules/comic/home/comic_home_controller.dart';
import 'package:zai_x/modules/comic/reader/comic_reader_controller.dart';
import 'package:zai_x/modules/comic/reader/comic_reader_page.dart';
import 'package:zai_x/modules/comic/search/comic_search_page.dart';
import 'package:zai_x/modules/comic/select_chapter/comic_select_chapter_page.dart';
import 'package:zai_x/modules/comic/special/special_list_page.dart';
import 'package:zai_x/modules/comic/special_detail/special_detail_page.dart';
import 'package:zai_x/modules/common/comment/add_comment_page.dart';
import 'package:zai_x/modules/common/comment/comment_page.dart';
import 'package:zai_x/modules/common/download/comic/comic_download_page.dart';
import 'package:zai_x/modules/common/download/comic/comic_downloaded_detail_page.dart';
import 'package:zai_x/modules/common/download/novel/novel_download_page.dart';
import 'package:zai_x/modules/common/download/novel/novel_downloaded_detail_page.dart';
import 'package:zai_x/modules/common/empty_page.dart';
import 'package:zai_x/modules/common/test_subroute_page.dart';
import 'package:zai_x/modules/common/webview/webview_page.dart';
import 'package:zai_x/modules/index/index_controller.dart';
import 'package:zai_x/modules/index/index_page.dart';
import 'package:zai_x/modules/news/detail/news_detail_page.dart';
import 'package:zai_x/modules/novel/category_detail/novel_category_detail_page.dart';
import 'package:zai_x/modules/novel/detail/novel_detail_page.dart';
import 'package:zai_x/models/novel/novel_detail_model.dart';
import 'package:zai_x/modules/novel/reader/novel_reader_controller.dart';
import 'package:zai_x/modules/novel/reader/novel_reader_page.dart';
import 'package:zai_x/modules/novel/search/novel_search_page.dart';
import 'package:zai_x/modules/novel/select_chapter/novel_select_chapter_page.dart';
import 'package:zai_x/modules/user/center/user_center_page.dart';
import 'package:zai_x/modules/user/comment/user_comment_page.dart';
import 'package:zai_x/modules/user/history/user_history_page.dart';
import 'package:zai_x/modules/user/level/user_exam_controller.dart';
import 'package:zai_x/modules/user/level/user_exam_page.dart';
import 'package:zai_x/modules/user/level/user_level_page.dart';
import 'package:zai_x/modules/user/local_favorite/local_favorite_page.dart';
import 'package:zai_x/modules/user/local_history/local_history_page.dart';
import 'package:zai_x/modules/user/settings/settings_page.dart';
import 'package:zai_x/modules/user/stats/reading_stats_page.dart';
import 'package:zai_x/modules/user/task/task_center_page.dart';
import 'package:zai_x/modules/user/profile/profile_edit_page.dart';
import 'package:zai_x/modules/user/subscribe/user_subscribe_pgae.dart';
import 'package:zai_x/modules/user/user_home_controller.dart';
import 'package:zai_x/routes/route_path.dart';
import 'package:zai_x/services/comic_download_service.dart';
import 'package:zai_x/services/novel_download_service.dart';
import 'package:get/get.dart';

class AppPages {
  AppPages._();
  static const kIndex = RoutePath.kIndex;
  static final routes = [
    GetPage(
      name: RoutePath.kIndex,
      page: () => const IndexPage(),
      bindings: [
        BindingsBuilder.put(
          () => IndexController(),
        ),
        BindingsBuilder.put(
          () => ComicHomeController(),
        ),
        BindingsBuilder.put(
          () => UserHomeController(),
        ),
      ],
    ),
    GetPage(
      name: RoutePath.kComicReader,
      page: () => const ComicReaderPage(),
      binding: BindingsBuilder.put(
        () => ComicReaderController(
          comicId: Get.arguments["comicId"],
          comicTitle: Get.arguments["comicTitle"],
          comicCover: Get.arguments["comicCover"],
          chapters: Get.arguments["chapters"],
          chapter: Get.arguments["chapter"],
          isLongComic: Get.arguments["isLongComic"] ?? false,
        ),
      ),
    ),
    GetPage(
      name: RoutePath.kNovelReader,
      page: () => _novelReaderArguments == null
          ? const _MissingNovelReaderArgumentsPage()
          : const NovelReaderPage(),
      binding: BindingsBuilder(() {
        final arguments = _novelReaderArguments;
        if (arguments == null) return;

        Get.put(
          NovelReaderController(
            novelId: _intArg(arguments['novelId']),
            novelTitle: arguments['novelTitle'] as String,
            novelCover: arguments['novelCover'] as String,
            chapters:
                (arguments['chapters'] as List).cast<NovelDetailChapter>(),
            chapter: arguments['chapter'] as NovelDetailChapter,
            firstChapterPage:
                _intArg(arguments['firstChapterPage'], fallback: 1),
            lastChapterPage: _intArg(arguments['lastChapterPage'], fallback: 1),
            hasPreviousChapterPage: arguments['hasPreviousChapterPage'] == true,
            hasNextChapterPage: arguments['hasNextChapterPage'] == true,
          ),
        );
      }),
    ),
    GetPage(
      name: RoutePath.kUserExam,
      page: () => const UserExamPage(),
      binding: BindingsBuilder.put(
        () => UserExamController(reviewFirst: Get.arguments == true),
      ),
    ),
  ];

  static int _intArg(Object? arg, {int fallback = 0}) {
    if (arg is int) return arg;
    if (arg is num) return arg.toInt();
    return int.tryParse('${arg ?? ''}') ?? fallback;
  }

  static Map? get _novelReaderArguments {
    final arguments = Get.arguments;
    if (arguments is! Map ||
        arguments['novelId'] is! num ||
        arguments['novelTitle'] is! String ||
        arguments['novelCover'] is! String ||
        arguments['chapters'] is! List<NovelDetailChapter> ||
        arguments['chapter'] is! NovelDetailChapter) {
      return null;
    }
    return arguments;
  }

  /// 定义子路由
  static Route<dynamic>? generateSubRoute(RouteSettings settings) {
    switch (settings.name) {
      case "/":
        return GetPageRoute(
          settings: settings,
          page: () => const EmptyPage(),
        );
      case RoutePath.kTestSubRoute:
        return GetPageRoute(
          settings: settings,
          transition: Transition.native,
          page: () => const TestSubRoutePage(),
        );
      case RoutePath.kNewsDetail:
        var parameter = settings.arguments as Map;
        return GetPageRoute(
          settings: settings,
          page: () => NewsDetailPage(
            title: parameter["title"],
            newsUrl: parameter["newsUrl"],
            newsId: parameter["newsId"],
          ),
        );
      case RoutePath.kComment:
        var parameter = settings.arguments as Map;
        return GetPageRoute(
          settings: settings,
          page: () => CommentPage(
            objId: parameter["objId"],
            type: parameter["type"],
          ),
        );
      case RoutePath.kCommentAdd:
        var parameter = settings.arguments as Map;
        return GetPageRoute(
          settings: settings,
          page: () => AddCommentPage(
            objId: parameter["objId"],
            type: parameter["type"],
            replyItem: parameter["replyItem"],
          ),
        );
      case RoutePath.kWebView:
        return GetPageRoute(
          settings: settings,
          page: () => WebViewPage(
            url: settings.arguments.toString(),
          ),
        );
      case RoutePath.kComicCategoryDetail:
        final categoryArg = settings.arguments;
        return GetPageRoute(
          settings: settings,
          page: () => CategoryDetailPage(
            categoryArg is Map
                ? (categoryArg["id"] as int)
                : categoryArg as int,
            tagName:
                categoryArg is Map ? categoryArg["tagName"] as String? : null,
          ),
        );
      case RoutePath.kSpecialDetail:
        final specialArg = settings.arguments;
        return GetPageRoute(
          settings: settings,
          page: () => SpecialDetailPage(
            specialArg is Map ? specialArg["id"] as int : specialArg as int,
            fromList: specialArg is Map && specialArg["fromList"] == true,
          ),
        );
      case RoutePath.kSpecialList:
        return GetPageRoute(
          settings: settings,
          page: () => SpecialListPage(),
        );
      case RoutePath.kComicAuthorDetail:
        return GetPageRoute(
          settings: settings,
          page: () => ComicAuthorDetailPage(
            _intArg(settings.arguments),
          ),
        );
      case RoutePath.kComicDetail:
        return GetPageRoute(
          settings: settings,
          page: () => ComicDetailPage(
            _intArg(settings.arguments),
          ),
        );
      case RoutePath.kComicSearch:
        return GetPageRoute(
          settings: settings,
          page: () => ComicSearchPage(
            keyword: settings.arguments.toString(),
          ),
        );
      case RoutePath.kNovelSearch:
        return GetPageRoute(
          settings: settings,
          page: () => NovelSearchPage(
            keyword: settings.arguments.toString(),
          ),
        );
      case RoutePath.kNovelCategoryDetail:
        return GetPageRoute(
          settings: settings,
          page: () => NovelCategoryDetailPage(
            _intArg(settings.arguments),
          ),
        );
      case RoutePath.kUserSubscribe:
        return GetPageRoute(
          settings: settings,
          page: () => UserSubscribePage(
            type: _intArg(settings.arguments),
          ),
        );
      case RoutePath.kUserHistory:
        return GetPageRoute(
          settings: settings,
          page: () => UserHistoryPage(
            type: _intArg(settings.arguments),
          ),
        );
      case RoutePath.kLocalHistory:
        return GetPageRoute(
          settings: settings,
          page: () => LocalHistoryPage(
            type: _intArg(settings.arguments),
          ),
        );
      case RoutePath.kSettings:
        return GetPageRoute(
          settings: settings,
          page: () => SettingsPage(
            index: _intArg(settings.arguments),
          ),
        );
      case RoutePath.kReadingStats:
        return GetPageRoute(
          settings: settings,
          page: () => const ReadingStatsPage(),
        );
      case RoutePath.kTaskCenter:
        return GetPageRoute(
          settings: settings,
          page: () => TaskCenterPage(),
        );
      case RoutePath.kUserLevel:
        return GetPageRoute(
          settings: settings,
          page: () => UserLevelPage(),
        );
      case RoutePath.kProfileEdit:
        return GetPageRoute(
          settings: settings,
          page: () => ProfileEditPage(),
        );
      case RoutePath.kNovelDetail:
        return GetPageRoute(
          settings: settings,
          page: () => NovelDetailPage(
            _intArg(settings.arguments),
          ),
        );
      case RoutePath.kComicDownloadSelect:
        return GetPageRoute(
          settings: settings,
          page: () => ComicSelectChapterPage(
            _intArg(settings.arguments),
          ),
        );
      case RoutePath.kComicDownload:
        return GetPageRoute(
          settings: settings,
          page: () => ComicDownloadPage(
            _intArg(settings.arguments),
          ),
        );
      case RoutePath.kComicDownloadDetail:
        return GetPageRoute(
          settings: settings,
          page: () => ComicDownloadedDetailPage(
            settings.arguments as ComicDownloadedItem,
          ),
        );
      case RoutePath.kNovelDownloadSelect:
        return GetPageRoute(
          settings: settings,
          page: () => NovelSelectChapterPage(
            _intArg(settings.arguments),
          ),
        );
      case RoutePath.kNovelDownload:
        return GetPageRoute(
          settings: settings,
          page: () => NovelDownloadPage(
            _intArg(settings.arguments),
          ),
        );
      case RoutePath.kNovelDownloadDetail:
        return GetPageRoute(
          settings: settings,
          page: () => NovelDownloadedDetailPage(
            settings.arguments as NovelDownloadedItem,
          ),
        );
      case RoutePath.kUserComment:
        return GetPageRoute(
          settings: settings,
          page: () => UserCommentPage(
            _intArg(settings.arguments),
          ),
        );
      case RoutePath.kUserCenter:
        return GetPageRoute(
          settings: settings,
          page: () => UserCenterPage(
            _intArg(settings.arguments),
          ),
        );
      case RoutePath.kLocalFavorite:
        return GetPageRoute(
          settings: settings,
          page: () => LocalFavoritePage(),
        );
      default:
        return GetPageRoute(page: () => const EmptyPage());
    }
  }
}

class _MissingNovelReaderArgumentsPage extends StatelessWidget {
  const _MissingNovelReaderArgumentsPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.menu_book_outlined, size: 40),
                const SizedBox(height: 16),
                const Text(
                  'Unable to open reader because the novel data is missing.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => Get.offAllNamed(AppPages.kIndex),
                  child: const Text('Back to home'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
