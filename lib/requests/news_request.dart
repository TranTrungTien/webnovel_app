import 'dart:convert';

import 'package:zai_x/app/app_error.dart';
import 'package:zai_x/app/i18n.dart';
import 'package:zai_x/models/news/news_banner_model.dart';
import 'package:zai_x/models/news/news_list_item_model.dart';
import 'package:zai_x/models/news/news_stat_model.dart';
import 'package:zai_x/models/news/news_tag_model.dart';
import 'package:zai_x/requests/common/api.dart';
import 'package:zai_x/requests/common/http_client.dart';
import 'package:zai_x/services/user_service.dart';

class NewsRequest {
  int _requireUid() {
    final uid = int.tryParse(UserService.instance.userId);
    if (uid == null) {
      throw AppError("请先登录".ui);
    }
    return uid;
  }

  /// 新闻分类
  Future<List<NewsTagModel>> category() async {
    var list = <NewsTagModel>[];
    var result = await HttpClient.instance.getJson(
      '/news/category',
    );
    for (var item in result["data"]["cateList"]) {
      list.add(NewsTagModel.fromJson(item));
    }
    return list;
  }

  /// 新闻Banner
  Future<List<NewsBannerModel>> banner() async {
    var list = <NewsBannerModel>[];
    var result = await HttpClient.instance.getJson('/news/recommend');
    for (var item in result["data"]["recommendList"]) {
      list.add(NewsBannerModel.fromJson(item));
    }
    return list;
  }

  /// 读取新闻列表
  Future<List<NewsListItemModel>> getNewsList(int id, int page) async {
    var result = await HttpClient.instance.getJson(
      '/news/list/$id/${id == 0 ? 2 : 3}/$page',
    );

    HttpClient.checkErrno(result);
    var list = <NewsListItemModel>[];
    for (var item in result["data"]["newsList"]) {
      list.add(NewsListItemModel.fromJson(item));
    }
    return list;
  }

  /// 新闻数据
  Future<NewsStatModel> stat(int newsId) async {
    var result = await HttpClient.instance.getJson(
      '/v3/article/total/$newsId.json',
      checkCode: true,
    );

    return NewsStatModel.fromJson(result);
  }

  /// 新闻点赞
  Future<bool> like(int newsId) async {
    await HttpClient.instance.getJson(
      '/article/mood/$newsId',
      checkCode: true,
    );

    return true;
  }

  /// 新闻检查收藏
  Future<bool> checkCollect(int newsId) async {
    final uid = _requireUid();
    var par = {"uid": uid, "sub_id": newsId};
    var parJson = jsonEncode(par);
    var sign = Api.sign(parJson, 'app_news_sub');

    var result = await HttpClient.instance.postJson(
      '/api/news/subscribe/check',
      baseUrl: Api.BASE_URL_INTERFACE,
      data: {
        "parm": parJson,
        "sign": sign,
      },
    );

    final decoded = result is String ? json.decode(result) : result;
    return decoded is Map && decoded["result"] == 809;
  }

  /// 新闻收藏
  Future<bool> collect(int newsId) async {
    final uid = _requireUid();
    var par = {"uid": uid, "sub_id": newsId};
    var parJson = jsonEncode(par);
    var sign = Api.sign(parJson, 'app_news_sub');

    var result = await HttpClient.instance.postJson(
      '/api/news/subscribe/add',
      baseUrl: Api.BASE_URL_INTERFACE,
      data: {
        "parm": parJson,
        "sign": sign,
      },
    );

    final decoded = result is String ? json.decode(result) : result;
    return decoded is Map && decoded["result"] == 1000;
  }

  /// 移除收藏
  Future<bool> delCollect(int newsId) async {
    final uid = _requireUid();
    var par = {"uid": uid, "sub_id": newsId};
    var parJson = jsonEncode(par);
    var sign = Api.sign(parJson, 'app_news_sub');

    var result = await HttpClient.instance.postJson(
      '/api/news/subscribe/del',
      baseUrl: Api.BASE_URL_INTERFACE,
      data: {
        "parm": parJson,
        "sign": sign,
      },
    );

    final decoded = result is String ? json.decode(result) : result;
    return decoded is Map && decoded["result"] == 1000;
  }
}
