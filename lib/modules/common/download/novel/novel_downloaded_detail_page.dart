import 'package:flutter/material.dart';
import 'package:zai_x/app/app_style.dart';
import 'package:zai_x/models/novel/novel_detail_model.dart';
import 'package:zai_x/modules/common/download/novel/novel_downloaded_detail_controller.dart';

import 'package:zai_x/services/novel_download_service.dart';
import 'package:get/get.dart';
import 'package:remixicon/remixicon.dart';
import 'package:zai_x/app/i18n.dart';

class NovelDownloadedDetailPage extends StatefulWidget {
  final NovelDownloadedItem info;
  const NovelDownloadedDetailPage(this.info, {super.key});

  @override
  State<NovelDownloadedDetailPage> createState() =>
      _NovelDownloadedDetailPageState();
}

class _NovelDownloadedDetailPageState extends State<NovelDownloadedDetailPage> {
  late final String _tag;
  late final NovelDownloadedDetailController controller;

  @override
  void initState() {
    super.initState();
    _tag = 'novel_downloaded_${widget.info.novelId}_${UniqueKey()}';
    controller = Get.put(
      NovelDownloadedDetailController(widget.info),
      tag: _tag,
    );
  }

  @override
  void dispose() {
    if (Get.isRegistered<NovelDownloadedDetailController>(tag: _tag)) {
      Get.delete<NovelDownloadedDetailController>(tag: _tag);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.info.novelName.i18n),
      ),
      body: ListView.builder(
        padding: AppStyle.edgeInsetsA12,
        itemCount: widget.info.volumes.length,
        itemBuilder: (_, i) {
          var item = widget.info.volumes[i];
          return _buildChapters(item);
        },
      ),
      bottomNavigationBar: BottomAppBar(
        child: SizedBox(
          height: 48,
          child: Obx(
            () => Column(
              children: [
                Visibility(
                  visible: !controller.editMode.value,
                  child: Row(
                    children: [
                      Expanded(
                        child: TextButton.icon(
                          style: TextButton.styleFrom(
                            textStyle: const TextStyle(fontSize: 14),
                          ),
                          onPressed: controller.setEditMode,
                          icon: const Icon(
                            Remix.checkbox_line,
                            size: 20,
                          ),
                          label: Text("选择".ui),
                        ),
                      ),
                      Expanded(
                        child: TextButton.icon(
                          style: TextButton.styleFrom(
                            textStyle: const TextStyle(fontSize: 14),
                          ),
                          onPressed: controller.toDetail,
                          icon: const Icon(
                            Remix.information_line,
                            size: 20,
                          ),
                          label: Text("详情".ui),
                        ),
                      ),
                      Expanded(
                        child: TextButton.icon(
                          style: TextButton.styleFrom(
                            textStyle: const TextStyle(fontSize: 14),
                          ),
                          onPressed: controller.toAddDownload,
                          icon: const Icon(
                            Remix.add_line,
                            size: 20,
                          ),
                          label: Text("追加".ui),
                        ),
                      ),
                      Expanded(
                        child: TextButton.icon(
                          style: TextButton.styleFrom(
                            textStyle: const TextStyle(fontSize: 14),
                          ),
                          onPressed: controller.read,
                          icon: const Icon(
                            Remix.play_line,
                            size: 20,
                          ),
                          label: Text("阅读".ui),
                        ),
                      ),
                    ],
                  ),
                ),
                Visibility(
                  visible: controller.editMode.value,
                  child: Row(
                    children: [
                      Expanded(
                        child: TextButton.icon(
                          style: TextButton.styleFrom(
                            textStyle: const TextStyle(fontSize: 14),
                          ),
                          onPressed: controller.selectAll,
                          icon: const Icon(
                            Remix.checkbox_line,
                            size: 20,
                          ),
                          label: Text("全选".ui),
                        ),
                      ),
                      Expanded(
                        child: TextButton.icon(
                          style: TextButton.styleFrom(
                            textStyle: const TextStyle(fontSize: 14),
                          ),
                          onPressed: controller.delete,
                          icon: const Icon(
                            Remix.delete_bin_line,
                            size: 20,
                          ),
                          label: Text("删除".ui),
                        ),
                      ),
                      Expanded(
                        child: TextButton.icon(
                          style: TextButton.styleFrom(
                            textStyle: const TextStyle(fontSize: 14),
                          ),
                          onPressed: controller.exitEditMode,
                          icon: const Icon(
                            Remix.close_line,
                            size: 20,
                          ),
                          label: Text("取消".ui),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChapters(NovelDetailVolume item) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: AppStyle.edgeInsetsV8,
          child: Row(children: [
            Expanded(
              child: Text(
                "${item.volumeName}(共${item.chapters.length}话)".ui,
                style: Get.textTheme.titleSmall,
              ),
            ),
          ]),
        ),
        ListView.separated(
            itemCount: item.chapters.length,
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            separatorBuilder: (_, i) => const Divider(
                  height: 1,
                ),
            itemBuilder: (_, i) {
              var chapter = item.chapters[i];

              return Obx(
                () => controller.editMode.value
                    ? CheckboxListTile(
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
                        value: controller.selectItems.contains(chapter),
                        onChanged: (e) {
                          controller.selectItem(chapter);
                        },
                      )
                    : ListTile(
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
                      ),
              );
            })
        // LayoutBuilder(builder: (ctx, constraints) {
        //   var count = constraints.maxWidth ~/ 160;
        //   if (count < 3) count = 3;

        //   return MasonryGridView.count(
        //     shrinkWrap: true,
        //     padding: EdgeInsets.zero,
        //     physics: const NeverScrollableScrollPhysics(),
        //     itemCount: item.chapters.length,
        //     itemBuilder: (_, i) {
        //       var chapter = item.chapters[i];

        //       return Tooltip(
        //         message: chapter.chapterName,
        //         child: Obx(
        //           () => controller.editMode.value
        //               ? OutlinedButton(
        //                   style: OutlinedButton.styleFrom(
        //                     foregroundColor:
        //                         controller.selectItems.contains(chapter)
        //                             ? Colors.blue
        //                             : Get.textTheme.bodyMedium!.color,
        //                     side: controller.selectItems.contains(chapter)
        //                         ? const BorderSide(color: Colors.blue)
        //                         : null,
        //                     textStyle: const TextStyle(fontSize: 14),
        //                     tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        //                     minimumSize: const Size.fromHeight(40),
        //                   ),
        //                   onPressed: () {
        //                     controller.selectItem(chapter);
        //                   },
        //                   child: Text(
        //                     item.chapters[i].chapterName,
        //                     textAlign: TextAlign.center,
        //                     overflow: TextOverflow.ellipsis,
        //                   ),
        //                 )
        //               : OutlinedButton(
        //                   style: OutlinedButton.styleFrom(
        //                     foregroundColor: item.chapters[i].chapterId ==
        //                             controller.history.value?.chapterId
        //                         ? Colors.blue
        //                         : Get.textTheme.bodyMedium!.color,
        //                     textStyle: const TextStyle(fontSize: 14),
        //                     tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        //                     minimumSize: const Size.fromHeight(40),
        //                   ),
        //                   onPressed: () {
        //                     controller.readChapter(item, chapter);
        //                   },
        //                   child: Text(
        //                     item.chapters[i].chapterName,
        //                     textAlign: TextAlign.center,
        //                     overflow: TextOverflow.ellipsis,
        //                   ),
        //                 ),
        //         ),
        //       );
        //     },
        //     crossAxisCount: count,
        //     crossAxisSpacing: 8,
        //     mainAxisSpacing: 8,
        //   );
        // })
      ],
    );
  }
}
