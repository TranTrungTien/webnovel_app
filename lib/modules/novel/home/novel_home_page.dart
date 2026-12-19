import 'package:flutter/material.dart';
import 'package:zai_x/modules/novel/home/category/novel_category_view.dart';
import 'package:zai_x/modules/novel/home/latest/novel_latest_view.dart';
import 'package:zai_x/modules/novel/home/novel_home_controller.dart';
import 'package:zai_x/modules/novel/home/recommend/novel_recommend_view.dart';
import 'package:zai_x/modules/novel/home/rank/novel_rank_view.dart';
import 'package:zai_x/widgets/tab_appbar.dart';
import 'package:get/get.dart';
import 'package:zai_x/app/i18n.dart';

class NovelHomePage extends GetView<NovelHomeController> {
  const NovelHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: TabAppBar(
        tabs: [
          Tab(text: "推荐".ui),
          Tab(text: "更新".ui),
          Tab(text: "分类".ui),
          Tab(text: "排行".ui),
        ],
        controller: controller.tabController,
        onSearchTap: controller.search,
        sectionTitle: '轻小说'.ui,
        searchPlaceholder: "搜索小说、作者或粘贴链接...".ui,
      ),
      body: TabBarView(
        controller: controller.tabController,
        children: [
          NovelRecommendView(),
          NovelLatestView(),
          NovelCategoryView(),
          NovelRankView(),
        ],
      ),
    );
  }
}
