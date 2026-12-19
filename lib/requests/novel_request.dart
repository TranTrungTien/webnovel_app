import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:zai_x/app/app_error.dart';
import 'package:zai_x/models/novel/category_filter_model.dart';
import 'package:zai_x/models/novel/category_model.dart';
import 'package:zai_x/models/novel/category_novel_model.dart';
import 'package:zai_x/models/novel/discover_model.dart';
import 'package:zai_x/models/novel/detail_model.dart';
import 'package:zai_x/models/novel/latest_model.dart';
import 'package:zai_x/models/novel/rank_model.dart';
import 'package:zai_x/models/novel/recommend_model.dart';
import 'package:zai_x/models/novel/search_model.dart';
import 'package:zai_x/models/novel/volume_detail_model.dart';
import 'package:zai_x/requests/common/api.dart';
import 'package:zai_x/requests/common/http_client.dart';
import 'package:zai_x/services/local_storage_service.dart';
import 'package:zai_x/app/i18n.dart';

class NovelRequest {
  /// 轻小说-推荐
  Future<List<NovelRecommendModel>> recommend() async {
    dynamic result;
    try {
      result = await HttpClient.instance.getJson('/novel/home',
          checkCode: true, withDefaultParameter: true);
    } on AppError catch (e) {
      if (e.code != 404) rethrow;
      result = await HttpClient.instance.getJson('/novel/recommend',
          checkCode: true, withDefaultParameter: true);
    }
    final sections = result is Map ? result["sections"] : null;
    final legacyList = result is Map ? result["recommendList"] : null;
    final items = sections is List ? sections : legacyList;
    return [
      for (final item in items ?? const [])
        NovelRecommendModel.fromJson(Map<String, dynamic>.from(item as Map)),
    ];
  }

  /// 轻小说-发现（男频 / 女频 / 完本）
  Future<NovelDiscoverResponseModel> discover({
    String? channel,
    String? sort,
    int page = 1,
    int size = 20,
  }) async {
    var result = await HttpClient.instance.getJson(
      '/novel/discover',
      queryParameters: {
        if (channel != null && channel.isNotEmpty) "discover_channel": channel,
        if (sort != null && sort.isNotEmpty) "sort": sort,
        "page": page,
        "size": size,
      },
      checkCode: true,
    );
    return NovelDiscoverResponseModel.fromJson(
      Map<String, dynamic>.from(result as Map),
    );
  }

  /// 轻小说-更新
  /// - [page] 页数从0开始
  Future<List<NovelLatestModel>> latest({int page = 1}) async {
    var list = <NovelLatestModel>[];
    var result = await HttpClient.instance.getJson(
      '/novel/filter/list',
      queryParameters: {
        //status=0&sortType=1&page=1&size=20&tagId=0
        "status": 0,
        "sortType": 1,
        "page": page,
        "size": 20,
      },
      checkCode: true,
    );
    for (var item in result["novelList"]) {
      list.add(NovelLatestModel.fromJson(item));
    }
    return list;
  }

  /// 轻小说-分类
  Future<List<NovelCategoryModel>> categores() async {
    var list = <NovelCategoryModel>[];
    var result = await HttpClient.instance.getJson(
      '/comic/filter/category',
      queryParameters: {
        "source": 2,
      },
      checkCode: true,
    );
    for (var item in result["cateList"]) {
      list.add(NovelCategoryModel.fromJson(item));
    }
    return list;
  }

  /// 分类-筛选
  Future<List<NovelCategoryFilterModel>> categoryFilter() async {
    var result = await HttpClient.instance.getJson(
      '/comic/filter/category',
      queryParameters: {"source": 2},
      checkCode: true,
    );
    var list = <NovelCategoryFilterItemModel>[];
    for (var item in result["cateList"]) {
      list.add(NovelCategoryFilterItemModel.fromJson(item));
    }
    return [
      NovelCategoryFilterModel(title: "题材".ui, items: list),
    ];
  }

  /// 分类下漫画
  /// - [cateId] 分类
  /// - [sort] 排序,0=人气,1=更新
  /// - [page] 页数，从0开始
  Future<List<NovelCategoryNovelModel>> categoryNovel({
    int cateId = 0,
    int status = 0,
    int sort = 0,
    int page = 1,
  }) async {
    var list = <NovelCategoryNovelModel>[];
    var result = await HttpClient.instance.getJson(
      '/novel/filter/list',
      queryParameters: {
        "tagId": cateId,
        "status": status,
        "sortType": sort,
        "page": page,
        "size": 20,
      },
      checkCode: true,
    );
    for (var item in result["novelList"]) {
      list.add(NovelCategoryNovelModel.fromJson(item));
    }
    return list;
  }

  /// 排行榜
  Future<List<NovelRankModel>> rank({
    required int tagId,
    required sort,
    int page = 0,
  }) async {
    var list = <NovelRankModel>[];
    var result = await HttpClient.instance.getJson(
      '/novel/rank/list',
      queryParameters: {
        "page": page,
        "tagId": tagId,
        "rankType": sort,
      },
      checkCode: true,
    );
    var resList = result['rankList'];
    for (var item in resList) {
      list.add(NovelRankModel.fromJson(item));
    }
    return list;
  }

  /// 排行榜-分类
  Future<Map<int, String>> rankFilter() async {
    var result = await HttpClient.instance.getJson(
      '/comic/filter/category',
      queryParameters: {
        "source": 2,
      },
      checkCode: true,
    );
    Map<int, String> map = {};
    for (var item in result["cateList"]) {
      map.addAll({
        item["tagId"]: item["title"],
      });
    }
    return map;
  }

  /// 轻小说搜索
  /// - [page] 页数从0开始
  /// - [keyword] 关键字
  Future<List<NovelSearchModel>> search(
      {required String keyword, int page = 1}) async {
    var list = <NovelSearchModel>[];
    var result = await HttpClient.instance.getJson(
      '/search/index',
      queryParameters: {
        "keyword": keyword,
        "page": page,
        "size": 20,
        "source": 1,
      },
      checkCode: true,
    );
    for (var item in result["list"]) {
      list.add(NovelSearchModel.fromJson(item));
    }
    return list;
  }

  /// 小说搜索热词
  Future<Map<int, String>> searchHotWord() async {
    var result = await HttpClient.instance.getJson(
      '/search/hot/1.json',
    );
    Map<int, String> map = {};
    for (var item in result) {
      map.addAll({
        item["id"]: item["name"],
      });
    }
    return map;
  }

  /// 小说详情
  Future<NovelDetailModel> novelDetail({
    required int novelId,
  }) async {
    var result = await HttpClient.instance.getJson(
      '/novel/detail/$novelId',
      needLogin: true,
      checkCode: true,
    );
    var data = NovelDetailModel.fromJson(result);

    return data;
  }

  /// 小说章节
  Future<NovelChapterPage> novelChapter({
    required int novelId,
    int page = 1,
    int pageSize = 50,
    int? aroundChapterId,
  }) async {
    var result = await HttpClient.instance.getJson(
      '/novel/chapter/$novelId',
      queryParameters: {
        "page": page,
        "pageSize": pageSize,
        if (aroundChapterId != null) "chapterId": aroundChapterId,
      },
      needLogin: true,
      checkCode: true,
    );
    return NovelChapterPage.fromJson(result as Map<String, dynamic>);
  }

  /// 小说正文内容
  /// - [volumeId] 卷ID
  /// - [chapterId] 章节ID
  /// - [cancel] 取消Token
  /// - [cache] 是否缓存
  Future<String> novelContent({
    required int volumeId,
    required int chapterId,
    CancelToken? cancel,
    bool cache = true,
  }) async {
    var localContent = await LocalStorageService.instance
        .getNovelContent(volumeId: volumeId, chapterId: chapterId);
    if (localContent != null) {
      return localContent;
    }
    final legacyContent =
        await LocalStorageService.instance.getLegacyNovelContent(
      volumeId: volumeId,
      chapterId: chapterId,
    );
    late final String result;
    try {
      result = await HttpClient.instance.getText(
        Api.getNovelContentUrl(volumeId: volumeId, chapterId: chapterId),
        baseUrl: "",
        withDefaultParameter: false,
        cancel: cancel,
        timeoutRetries: 1,
      );
    } catch (_) {
      if (cancel?.isCancelled ?? false) rethrow;
      if (legacyContent != null) return legacyContent;
      rethrow;
    }
    if (cache) {
      await LocalStorageService.instance.saveNovelContent(
        volumeId: volumeId,
        chapterId: chapterId,
        content: result,
      );
    }

    return result;
  }

  /// 流式获取小说章节翻译（SSE）
  Stream<NovelStreamEvent> streamNovelChapter({
    required int volumeId,
    required int chapterId,
    CancelToken? cancel,
  }) async* {
    final response = await HttpClient.instance.dio.get<ResponseBody>(
      Api.getNovelStreamUrl(volumeId: volumeId, chapterId: chapterId),
      cancelToken: cancel,
      options: Options(
        responseType: ResponseType.stream,
        headers: const {
          'Accept': 'text/event-stream',
          'Cache-Control': 'no-cache',
        },
        receiveTimeout: const Duration(seconds: 120),
      ),
    );

    final body = response.data;
    if (body == null) {
      throw Exception('Empty SSE response stream');
    }

    String currentEvent = 'message';
    final dataLines = <String>[];

    await for (final line in body.stream
        .cast<List<int>>()
        .transform(utf8.decoder)
        .transform(const LineSplitter())) {
      if (line.isEmpty) {
        if (dataLines.isNotEmpty) {
          final rawData = dataLines.join('\n');
          dataLines.clear();
          final ev = NovelStreamEvent.tryParse(currentEvent, rawData);
          currentEvent = 'message';
          if (ev != null) yield ev;
        }
        continue;
      }
      if (line.startsWith(':')) continue;
      if (line.startsWith('event:')) {
        currentEvent = line.substring(6).trim();
      } else if (line.startsWith('data:')) {
        dataLines.add(line.substring(5).trimLeft());
      }
    }

    if (dataLines.isNotEmpty) {
      final ev = NovelStreamEvent.tryParse(currentEvent, dataLines.join('\n'));
      if (ev != null) yield ev;
    }
  }

  /// 提交段落译文校对反馈（锁定译文并训练 AI 记忆）
  Future<Map<String, dynamic>> submitParagraphFeedback({
    required int volumeId,
    required int chapterId,
    required int seqIndex,
    required int rating,
    required String issueType,
    String? correctedVi,
  }) async {
    final result = await HttpClient.instance.postJson(
      Api.getNovelParagraphFeedbackUrl(),
      baseUrl: '',
      data: {
        'volumeId': volumeId,
        'chapterId': chapterId,
        'seqIndex': seqIndex,
        'rating': rating,
        'issueType': issueType,
        if (correctedVi != null && correctedVi.trim().isNotEmpty)
          'correctedVi': correctedVi.trim(),
      },
      needLogin: true,
      checkCode: true,
    );
    return result is Map<String, dynamic> ? result : <String, dynamic>{};
  }
}

class NovelStreamEvent {
  final String
      type; // title_translated | paragraph_translated | done | error | ping
  final int? seqIndex;
  final String? textVi;
  final String? titleVi;
  final bool isHumanLocked;
  final String? message;

  const NovelStreamEvent({
    required this.type,
    this.seqIndex,
    this.textVi,
    this.titleVi,
    this.isHumanLocked = false,
    this.message,
  });

  static NovelStreamEvent? tryParse(String eventName, String rawData) {
    if (eventName == 'ping') return const NovelStreamEvent(type: 'ping');
    try {
      final decoded = jsonDecode(rawData);
      if (decoded is! Map) return null;
      return NovelStreamEvent(
        type: eventName,
        seqIndex: int.tryParse(
            '${decoded['seqIndex'] ?? decoded['seq_index'] ?? ''}'),
        textVi: (decoded['textVi'] ?? decoded['text_translated'])?.toString(),
        titleVi: (decoded['titleVi'] ?? decoded['title_vi'])?.toString(),
        isHumanLocked: decoded['isHumanLocked'] == true ||
            decoded['is_human_locked'] == true,
        message: decoded['message']?.toString(),
      );
    } catch (_) {
      return null;
    }
  }
}
