import 'package:flutter/material.dart';
import 'package:zai_x/widgets/app_icon_button.dart';
import 'package:zai_x/app/app_style.dart';
import 'package:zai_x/models/novel/search_model.dart';
import 'package:zai_x/modules/novel/search/novel_search_controller.dart';
import 'package:zai_x/routes/app_navigator.dart';
import 'package:zai_x/widgets/ai_search_view.dart';
import 'package:zai_x/widgets/net_image.dart';
import 'package:zai_x/widgets/page_list_view.dart';
import 'package:zai_x/widgets/search_suggestion_view.dart';
import 'package:get/get.dart';
import 'package:zai_x/app/i18n.dart';
import 'package:zai_x/models/novel/metadata_field.dart';
import 'package:zai_x/widgets/novel_source_badge.dart';

class NovelSearchPage extends StatefulWidget {
  final String keyword;
  const NovelSearchPage({this.keyword = "", super.key});

  @override
  State<NovelSearchPage> createState() => _NovelSearchPageState();
}

class _NovelSearchPageState extends State<NovelSearchPage> {
  late final String _tag;
  late final NovelSearchController controller;

  @override
  void initState() {
    super.initState();
    _tag = 'novel_search_${UniqueKey()}';
    controller = Get.put(NovelSearchController(widget.keyword), tag: _tag);
  }

  @override
  void dispose() {
    if (Get.isRegistered<NovelSearchController>(tag: _tag)) {
      Get.delete<NovelSearchController>(tag: _tag);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: 8,
        title: SizedBox(
          height: 40,
          child: Obx(
            () => TextField(
              controller: controller.searchController,
              autofocus: true,
              decoration: InputDecoration(
                hintText: controller.ai.enabled.value
                    ? "用一句话描述想看的轻小说".ui
                    : "搜索轻小说".ui,
                contentPadding: AppStyle.edgeInsetsH12,
                border: const OutlineInputBorder(),
                prefixIcon: SizedBox(
                  width: 48,
                  child: AppIconButton(
                    onPressed: () {
                      AppNavigator.closePage();
                    },
                    icon: const Icon(Icons.arrow_back),
                  ),
                ),
                suffixIcon: SizedBox(
                  width: 48,
                  child: AppIconButton(
                    onPressed: controller.submit,
                    icon: const Icon(Icons.search),
                  ),
                ),
              ),
              onSubmitted: (e) {
                controller.submit();
              },
              onChanged: controller.onKeywordChanged,
            ),
          ),
        ),
        bottom: controller.ai.available
            ? PreferredSize(
                preferredSize: const Size.fromHeight(42),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Obx(
                      () => AiSearchToggle(
                        value: controller.ai.enabled.value,
                        onChanged: controller.setAiMode,
                      ),
                    ),
                  ),
                ),
              )
            : null,
      ),
      body: Stack(
        children: [
          PageListView(
            pageController: controller,
            firstRefresh: false,
            showPageLoadding: true,
            loadingMessage: "正在搜索小说...".ui,
            separatorBuilder: (context, i) => Divider(
              endIndent: 12,
              indent: 12,
              color: Colors.grey.withValues(alpha: .2),
              height: 1,
            ),
            itemBuilder: (context, i) {
              var item = controller.list[i];
              return buildItem(item);
            },
          ),
          if (controller.ai.available)
            Positioned.fill(
              child: Obx(
                () => Offstage(
                  offstage: !controller.ai.visible.value,
                  child: Container(
                    color: Get.theme.scaffoldBackgroundColor,
                    child: AiSearchResultView(
                      session: controller.ai,
                      onOpen: AppNavigator.toNovelDetail,
                    ),
                  ),
                ),
              ),
            ),
          Positioned.fill(
            child: Obx(
              () => Offstage(
                offstage: !controller.showHotWord.value &&
                    controller.suggestions.isEmpty,
                child: Container(
                  color: Get.theme.scaffoldBackgroundColor,
                  child: SearchSuggestionView(
                    history: controller.searchHistory.toList(),
                    suggestions: controller.suggestions.toList(),
                    onSearch: controller.searchKeyword,
                    onRemoveHistory: controller.removeHistory,
                    onClearHistory: controller.clearHistory,
                    onOpen: AppNavigator.toNovelDetail,
                    aiMode: controller.ai.enabled.value,
                    examples: AiSearchExamples.novel,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildItem(NovelSearchModel item) {
    return InkWell(
      onTap: () {
        AppNavigator.toNovelDetail(item.id);
      },
      child: Container(
        padding: AppStyle.edgeInsetsA12,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            NetImage(
              item.cover ?? "",
              width: 80,
              height: 110,
              borderRadius: 4,
            ),
            AppStyle.hGap12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          item.title.i18n,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 6),
                      NovelSourceBadge(fields: item.metadata),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text.rich(
                    TextSpan(children: [
                      const WidgetSpan(
                          child: Icon(
                        Icons.account_circle,
                        color: Colors.grey,
                        size: 18,
                      )),
                      const TextSpan(
                        text: " ",
                      ),
                      TextSpan(
                          text: item.authors,
                          style:
                              const TextStyle(color: Colors.grey, fontSize: 14))
                    ]),
                  ),
                  AppStyle.vGap4,
                  Text((item.types ?? "").i18n,
                      style: const TextStyle(color: Colors.grey, fontSize: 14)),
                  if (novelMetadataSummaryExcludingSource(item.metadata)
                      .isNotEmpty)
                    Text(novelMetadataSummaryExcludingSource(item.metadata),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style:
                            const TextStyle(color: Colors.grey, fontSize: 12)),
                  AppStyle.vGap4,
                  Text((item.lastName ?? "").i18n,
                      style: const TextStyle(color: Colors.grey, fontSize: 14)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
