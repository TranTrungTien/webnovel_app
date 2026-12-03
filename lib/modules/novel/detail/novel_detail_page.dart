import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';
import 'package:zai_x/app/app_color.dart';
import 'package:zai_x/app/app_style.dart';
import 'package:zai_x/app/utils.dart';
import 'package:zai_x/modules/novel/detail/novel_detail_controller.dart';
import 'package:zai_x/widgets/net_image.dart';
import 'package:zai_x/widgets/status/app_error_widget.dart';
import 'package:zai_x/widgets/status/app_loadding_widget.dart';
import 'package:zai_x/widgets/custom_header.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:remixicon/remixicon.dart';
import 'package:zai_x/app/i18n.dart';

class NovelDetailPage extends StatelessWidget {
  final int id;
  final NovelDetailControler controller;
  NovelDetailPage(this.id, {super.key})
      : controller = Get.put(
          NovelDetailControler(id),
          tag: DateTime.now().millisecondsSinceEpoch.toString(),
        );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Obx(
          () => Text(
            controller.detail.value.name.isEmpty
                ? "小说详情".ui
                : controller.detail.value.name,
          ),
        ),
        actions: [
          IconButton(
            onPressed: controller.share,
            icon: const Icon(Icons.share),
          ),
        ],
      ),
      body: Stack(
        children: [
          Obx(
            () => Offstage(
              offstage: controller.detail.value.novelId == 0,
              child: EasyRefresh(
                header: paperPlaneHeader(),
                onRefresh: controller.refreshDetail,
                child: ListView(
                  padding: AppStyle.edgeInsetsA12,
                  children: [
                    _buildHeader(),
                    Obx(
                      () => Offstage(
                        offstage: controller.history.value == null,
                        child: Column(
                          children: [
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                "上次看到：${controller.history.value?.volumeName ?? ""} ${controller.history.value?.chapterName ?? ""}"
                                    .ui,
                                style: Get.textTheme.titleSmall,
                              ),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () {
                                controller.read();
                              },
                            ),
                            Divider(
                              color: Colors.grey.withValues(alpha: .2),
                              height: 1.0,
                            ),
                          ],
                        ),
                      ),
                    ),
                    _buildChapter(),
                  ],
                ),
              ),
            ),
          ),
          Obx(() {
            final message = controller.pageLoadding.value
                ? "正在加载小说信息和目录...".ui
                : controller.isLocatingHistory.value
                    ? "正在定位上次阅读章节...".ui
                    : null;
            return message == null
                ? const SizedBox.shrink()
                : AppLoaddingWidget(message: message);
          }),
          Obx(
            () => Offstage(
              offstage: !controller.pageError.value,
              child: AppErrorWidget(
                errorMsg: controller.errorMsg.value,
                onRefresh: () => controller.loadDetail(),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        elevation: 2,
        onPressed: controller.read,
        child: const Icon(Icons.play_circle_outline_rounded),
      ),
      bottomNavigationBar: BottomAppBar(
        child: SizedBox(
          height: 48,
          child: Row(
            children: [
              Expanded(
                child: Obx(
                  () => TextButton.icon(
                    style: TextButton.styleFrom(
                      textStyle: const TextStyle(fontSize: 14),
                    ),
                    onPressed: controller.subscribe,
                    icon: Icon(
                      controller.subscribeStatus.value
                          ? Remix.heart_fill
                          : Remix.heart_line,
                      size: 20,
                    ),
                    label: Text(
                        controller.subscribeStatus.value ? "取消".ui : "订阅".ui),
                  ),
                ),
              ),
              Expanded(
                child: TextButton.icon(
                  style: TextButton.styleFrom(
                    textStyle: const TextStyle(fontSize: 14),
                  ),
                  onPressed: controller.comment,
                  icon: const Icon(
                    Remix.chat_2_line,
                    size: 20,
                  ),
                  label: Text("评论".ui),
                ),
              ),
              Expanded(
                child: TextButton.icon(
                  style: TextButton.styleFrom(
                    textStyle: const TextStyle(fontSize: 14),
                  ),
                  onPressed: controller.download,
                  icon: const Icon(
                    Remix.download_line,
                    size: 20,
                  ),
                  label: Text("下载".ui),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        //信息
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            NetImage(
              controller.detail.value.cover,
              width: 120,
              height: 160,
              borderRadius: 4,
            ),
            AppStyle.hGap12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text(
                    controller.detail.value.name.i18n,
                    style: Get.textTheme.titleMedium,
                  ),
                  AppStyle.vGap8,
                  _buildInfoItems(
                    iconData: Remix.user_smile_line,
                    children: controller.detail.value.authors
                        .split("/")
                        .map(
                          (e) => GestureDetector(
                            onTap: () => controller.toAuthorDetail(e),
                            child: Text(
                              e,
                              style: TextStyle(
                                fontSize: 14,
                                height: 1.2,
                                decoration: TextDecoration.underline,
                                color: Get.isDarkMode
                                    ? Colors.white
                                    : AppColor.black333,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  if (controller.detail.value.types.isNotEmpty)
                    _buildInfoItems(
                      iconData: Remix.hashtag,
                      children: controller.detail.value.types
                          .map(
                            (tag) => Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: Theme.of(Get.context!)
                                    .colorScheme
                                    .primaryContainer
                                    .withValues(alpha: 0.45),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                tag,
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  _buildInfo(
                    title:
                        "字数:${NumberFormat.decimalPattern(AppI18n.locale.toString()).format(controller.detail.value.wordCount)}"
                            .ui,
                    iconData: Remix.book_open_line,
                  ),
                  _buildInfo(
                    title:
                        "章节数:${controller.detail.value.sourceChapterCount}".ui,
                    iconData: Icons.format_list_numbered,
                  ),
                  _buildInfo(
                    title: controller.detail.value.lastUpdateTime > 0
                        ? "${Utils.formatTimestampToDate(controller.detail.value.lastUpdateTime)} ${controller.detail.value.status}"
                        : controller.detail.value.status,
                    iconData: Icons.schedule,
                  ),
                ],
              ),
            ),
          ],
        ),
        AppStyle.vGap12,
        GestureDetector(
          onTap: () {
            controller.expandDescription.value =
                !controller.expandDescription.value;
          },
          child: Text(
            controller.detail.value.introduction.i18n,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 14,
            ),
            maxLines: controller.expandDescription.value ? 999 : 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        AppStyle.vGap12,
        Obx(
          () => SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: controller.read,
              icon: const Icon(Icons.menu_book_rounded, size: 18),
              label: Text(
                controller.history.value != null ? "继续阅读".ui : "立即阅读".ui,
              ),
            ),
          ),
        ),
        AppStyle.vGap12,
        Divider(
          color: Colors.grey.withValues(alpha: .2),
          height: 1.0,
        ),
      ],
    );
  }

  Widget _buildChapter() {
    return Obx(
      () => Column(
        children: controller.detail.value.volume
            .map(
              (item) => ExpansionTile(
                title: Text(
                  "${item.volumeName}(共${controller.totalChapterCount}章)".ui,
                  style: Get.textTheme.titleSmall,
                ),
                tilePadding: AppStyle.edgeInsetsH4,
                children: [
                  ListView.separated(
                    shrinkWrap: true,
                    padding: EdgeInsets.zero,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: item.chapters.length,
                    separatorBuilder: (_, i) => const Divider(
                      height: 1,
                    ),
                    itemBuilder: (context, i) {
                      var chapter = item.chapters[i];
                      return ListTile(
                        title: Text(
                          chapter.chapterName.i18n,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Get.textTheme.bodyMedium!.copyWith(
                            color: controller.history.value?.chapterId ==
                                    chapter.chapterId
                                ? Colors.blue
                                : null,
                          ),
                        ),
                        contentPadding: AppStyle.edgeInsetsA4,
                        visualDensity: const VisualDensity(
                            vertical: VisualDensity.minimumDensity),
                        onTap: () {
                          controller.readChapter(item, chapter);
                        },
                      );
                    },
                  ),
                  if (controller.hasMoreChapters)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Obx(
                        () => TextButton.icon(
                          onPressed: controller.isLoadingMoreChapters.value
                              ? null
                              : controller.loadMoreChapters,
                          icon: controller.isLoadingMoreChapters.value
                              ? const AppLoaddingWidget.compact(width: 24)
                              : const Icon(Icons.expand_more),
                          label: Text(
                            controller.isLoadingMoreChapters.value
                                ? "正在加载章节...".ui
                                : "加载更多章节（${item.chapters.length}/${controller.totalChapterCount}）"
                                    .ui,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildInfo({
    required String title,
    IconData iconData = Icons.tag,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            iconData,
            color: Colors.grey,
            size: 16,
          ),
          AppStyle.hGap8,
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 14,
                color: Get.isDarkMode ? Colors.white : AppColor.black333,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItems({
    required List<Widget> children,
    IconData iconData = Icons.tag,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            iconData,
            color: Colors.grey,
            size: 16,
          ),
          AppStyle.hGap8,
          Expanded(
            child: Wrap(
              spacing: 8,
              children: children,
            ),
          ),
        ],
      ),
    );
  }
}
