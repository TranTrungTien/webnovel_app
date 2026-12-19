import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';
import 'package:zai_x/models/novel/novel_detail_model.dart';

import 'package:zai_x/modules/novel/select_chapter/novel_select_chapter_controller.dart';
import 'package:zai_x/services/novel_download_service.dart';
import 'package:zai_x/widgets/status/app_error_widget.dart';
import 'package:zai_x/widgets/status/app_loadding_widget.dart';
import 'package:zai_x/widgets/custom_header.dart';
import 'package:get/get.dart';
import 'package:remixicon/remixicon.dart';
import 'package:zai_x/app/i18n.dart';

class NovelSelectChapterPage extends StatefulWidget {
  final int novelId;
  const NovelSelectChapterPage(this.novelId, {super.key});

  @override
  State<NovelSelectChapterPage> createState() => _NovelSelectChapterPageState();
}

class _NovelSelectChapterPageState extends State<NovelSelectChapterPage> {
  late final String _tag;
  late final NovelSelectChapterController controller;

  @override
  void initState() {
    super.initState();
    _tag = 'novel_select_chapter_${widget.novelId}_${UniqueKey()}';
    controller =
        Get.put(NovelSelectChapterController(widget.novelId), tag: _tag);
  }

  @override
  void dispose() {
    if (Get.isRegistered<NovelSelectChapterController>(tag: _tag)) {
      Get.delete<NovelSelectChapterController>(tag: _tag);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("选择下载章节".ui),
        actions: [
          TextButton(
            onPressed: controller.toDownloadManage,
            child: Text("下载管理".ui),
          ),
        ],
      ),
      body: Stack(
        children: [
          EasyRefresh(
            header: paperPlaneHeader(),
            onRefresh: controller.loadDetail,
            child: _buildVolumes(),
          ),
          Obx(() => controller.pageLoadding.value
              ? AppLoaddingWidget(message: "正在加载章节目录...".ui)
              : const SizedBox.shrink()),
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
      bottomNavigationBar: BottomAppBar(
        child: SizedBox(
          height: 48,
          child: Row(
            children: [
              Expanded(
                child: Obx(() => TextButton.icon(
                      style: TextButton.styleFrom(
                        textStyle: const TextStyle(fontSize: 14),
                      ),
                      onPressed: controller.isSelectingAll.value
                          ? null
                          : controller.selectAll,
                      icon: controller.isSelectingAll.value
                          ? const AppLoaddingWidget.compact()
                          : const Icon(Remix.checkbox_line, size: 20),
                      label: Text(controller.isSelectingAll.value
                          ? "正在加载 ${controller.volumes.fold<int>(0, (sum, volume) => sum + volume.chapters.length)}/${controller.totalChapterCount}"
                              .ui
                          : "全选".ui),
                    )),
              ),
              Expanded(
                child: TextButton.icon(
                  style: TextButton.styleFrom(
                    textStyle: const TextStyle(fontSize: 14),
                  ),
                  onPressed: controller.cleanAll,
                  icon: const Icon(
                    Remix.checkbox_blank_line,
                    size: 20,
                  ),
                  label: Text("取消选中".ui),
                ),
              ),
              Expanded(
                child: TextButton.icon(
                  style: TextButton.styleFrom(
                    textStyle: const TextStyle(fontSize: 14),
                  ),
                  onPressed: controller.startDownload,
                  icon: const Icon(
                    Remix.download_line,
                    size: 20,
                  ),
                  label: Text("下载选中".ui),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVolumes() {
    return Obx(
      () => ListView.builder(
        padding: EdgeInsets.zero,
        itemCount: controller.volumes.length,
        itemBuilder: (_, i) {
          var item = controller.volumes[i];
          return _buildChapters(item);
        },
      ),
    );
  }

  Widget _buildChapters(NovelDetailVolume item) {
    return Obx(
      () {
        var volume = controller.selectIds[item.volumeId]!;
        return ExpansionTile(
          title: Text(
            "${item.volumeName}(共${controller.totalChapterCount}话)".ui,
          ),
          leading: SizedBox(
            width: 40,
            child: Checkbox(
              value: item.chapters.isNotEmpty &&
                  volume.length == item.chapters.length,
              onChanged: (e) {
                if (e == true) {
                  volume.addAll(
                    item.chapters
                        .where((x) => !NovelDownloadService.instance.downloadIds
                            .contains(
                                "${widget.novelId}_${x.volumeId}_${x.chapterId}"))
                        .map((e) => e.chapterId),
                  );
                } else {
                  volume.clear();
                }
              },
            ),
          ),
          children: [
            ...item.chapters.map(
              (chapter) => CheckboxListTile(
                value: volume.contains(chapter.chapterId),
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(
                  chapter.chapterName.i18n,
                  style: Get.textTheme.titleSmall,
                ),
                enabled: !NovelDownloadService.instance.downloadIds.contains(
                    "${widget.novelId}_${chapter.volumeId}_${chapter.chapterId}"),
                subtitle: NovelDownloadService.instance.downloadIds.contains(
                        "${widget.novelId}_${chapter.volumeId}_${chapter.chapterId}")
                    ? Text("已下载".ui)
                    : null,
                onChanged: (e) {
                  if (e == true) {
                    volume.add(chapter.chapterId);
                  } else {
                    volume.remove(chapter.chapterId);
                  }
                },
              ),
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
                        ? const AppLoaddingWidget.compact()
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
        );
      },
    );
  }
}
