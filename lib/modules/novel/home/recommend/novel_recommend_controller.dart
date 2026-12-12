import 'dart:async';

import 'package:zai_x/app/controller/base_controller.dart';
import 'package:zai_x/models/novel/recommend_model.dart';
import 'package:zai_x/modules/novel/home/novel_home_controller.dart';
import 'package:zai_x/requests/novel_request.dart';
import 'package:zai_x/routes/app_navigator.dart';

import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher_string.dart';
import 'package:zai_x/app/i18n.dart';

class NovelRecommendController extends BasePageController<NovelRecommendModel> {
  final NovelRequest request = NovelRequest();

  @override
  Future<List<NovelRecommendModel>> getData(int page, int pageSize) async {
    var ls = await request.recommend();
    return ls;
  }

  void openDetail(NovelRecommendItemModel item) {
    if (item.type == null || item.type == 2) {
      AppNavigator.toNovelDetail(item.objId ?? item.id ?? 0);
    } else if (item.type == 1) {
      AppNavigator.toComicDetail(item.objId ?? 0);
    } else if (item.type == 5) {
      AppNavigator.toSpecialDetail(item.objId ?? 0);
    } else if (item.type == 6) {
      AppNavigator.toWebView(item.url ?? "");
    } else if (item.type == 7) {
      AppNavigator.toNewsDetail(
        url: item.url ?? "",
        newsId: item.objId ?? 0,
        title: item.title,
      );
    } else if (item.type == 8) {
      AppNavigator.toComicAuthorDetail(item.objId ?? 0);
    } else if (item.type == 13) {
      launchUrlString(
          "http://m.forum.idmzj.com/thread/detail?tid=${item.objId}");
    } else if (item.type == 18) {
      AppNavigator.toSpecialList();
    } else {
      SmartDialog.showToast("未知类型，无法跳转".ui);
    }
  }

  void toLatest() {
    Get.find<NovelHomeController>().tabController.animateTo(1);
  }

  void toCategories() {
    Get.find<NovelHomeController>().tabController.animateTo(2);
  }

  void toRank() {
    Get.find<NovelHomeController>().tabController.animateTo(3);
  }

  void toSearch({String keyword = ""}) {
    AppNavigator.toNovelSearch(keyword: keyword);
  }

  void openMore(String feedId) {
    switch (feedId) {
      case 'ranking_clicks':
        toRank();
        return;
      case 'categories':
        toCategories();
        return;
      case 'latest_updated':
      case 'completed':
      default:
        toLatest();
        return;
    }
  }

  void toMySubscribe() {}
}
