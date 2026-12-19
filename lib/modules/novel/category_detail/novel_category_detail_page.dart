import 'package:flutter/material.dart';
import 'package:zai_x/widgets/app_icon_button.dart';
import 'package:zai_x/app/app_style.dart';
import 'package:zai_x/modules/novel/category_detail/novel_category_detail_controller.dart';
import 'package:zai_x/routes/app_navigator.dart';
import 'package:zai_x/widgets/net_image.dart';
import 'package:zai_x/widgets/page_grid_view.dart';
import 'package:zai_x/widgets/shadow_card.dart';
import 'package:get/get.dart';
import 'package:remixicon/remixicon.dart';
import 'package:zai_x/app/i18n.dart';
import 'package:zai_x/models/novel/metadata_field.dart';
import 'package:zai_x/widgets/novel_source_badge.dart';

class NovelCategoryDetailPage extends StatefulWidget {
  final int id;
  const NovelCategoryDetailPage(this.id, {super.key});

  @override
  State<NovelCategoryDetailPage> createState() =>
      _NovelCategoryDetailPageState();
}

class _NovelCategoryDetailPageState extends State<NovelCategoryDetailPage> {
  late final String _tag;
  late final NovelCategoryDetailController controller;

  @override
  void initState() {
    super.initState();
    _tag = 'novel_category_${widget.id}_${UniqueKey()}';
    controller = Get.put(NovelCategoryDetailController(widget.id), tag: _tag);
  }

  @override
  void dispose() {
    if (Get.isRegistered<NovelCategoryDetailController>(tag: _tag)) {
      Get.delete<NovelCategoryDetailController>(tag: _tag);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Obx(
          () => Text(
            controller.getTitle(),
          ),
        ),
        actions: [
          Builder(
            builder: (BuildContext context) => AppIconButton(
              icon: const Icon(Remix.filter_line),
              onPressed: () {
                Scaffold.of(context).openEndDrawer();
              },
            ),
          )
        ],
      ),
      endDrawer: Drawer(
        child: Obx(
          () => SafeArea(
            child: ListView.builder(
              padding: AppStyle.edgeInsetsA12.copyWith(top: 12),
              itemCount: controller.filters.length,
              itemBuilder: (context, i) {
                var item = controller.filters[i];
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: AppStyle.edgeInsetsV12,
                      child: Text(
                        item.title.i18n,
                        style: Get.textTheme.titleMedium,
                      ),
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: item.items
                          .map(
                            (x) => OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                foregroundColor: x.tagId == item.selectId.value
                                    ? Colors.blue
                                    : Colors.grey,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  side: BorderSide(
                                    color: x.tagId == item.selectId.value
                                        ? Theme.of(context)
                                            .colorScheme
                                            .secondary
                                        : Colors.transparent,
                                  ),
                                ),
                              ),
                              child: Text(
                                x.tagName.i18n,
                                style: const TextStyle(
                                  fontSize: 14,
                                ),
                              ),
                              onPressed: () async {
                                item.selectId.value = x.tagId;

                                Navigator.pop(context);
                                controller.refreshData();
                              },
                            ),
                          )
                          .toList(),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
      body: LayoutBuilder(builder: (context, constraints) {
        var count = constraints.maxWidth ~/ 160;
        if (count < 3) count = 3;
        return PageGridView(
          pageController: controller,
          firstRefresh: true,
          showPageLoadding: true,
          loadingMessage: "加载中...".ui,
          crossAxisCount: count,
          padding: AppStyle.edgeInsetsA12,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          itemBuilder: (context, i) {
            var item = controller.list[i];
            return ShadowCard(
              onTap: () {
                AppNavigator.toNovelDetail(item.id);
              },
              radius: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AspectRatio(
                    aspectRatio: 27 / 36,
                    child: NetImage(
                      item.cover ?? "",
                      borderRadius: 4,
                    ),
                  ),
                  AppStyle.vGap4,
                  Padding(
                    padding: AppStyle.edgeInsetsH4,
                    child: Text(
                      item.title.i18n,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        height: 1.2,
                      ),
                    ),
                  ),
                  if (novelSourceSite(item.metadata) != null)
                    Padding(
                      padding: AppStyle.edgeInsetsH4,
                      child: NovelSourceBadge(
                        fields: item.metadata,
                        compact: true,
                      ),
                    ),
                  if (novelMetadataSummaryExcludingSource(item.metadata)
                      .isNotEmpty)
                    Padding(
                      padding: AppStyle.edgeInsetsH4,
                      child: Text(
                        novelMetadataSummaryExcludingSource(item.metadata),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style:
                            const TextStyle(color: Colors.grey, fontSize: 11),
                      ),
                    ),
                  AppStyle.vGap4,
                  Padding(
                    padding: AppStyle.edgeInsetsH4,
                    child: Text(
                      (item.authors ?? "").i18n,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 12.0,
                        height: 1.2,
                      ),
                    ),
                  ),
                  AppStyle.vGap4,
                ],
              ),
            );
          },
        );
      }),
    );
  }
}
