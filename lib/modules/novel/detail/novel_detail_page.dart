import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';
import 'package:zai_x/widgets/app_icon_button.dart';
import 'package:zai_x/app/app_style.dart';
import 'package:zai_x/app/responsive.dart';
import 'package:zai_x/models/novel/detail_model.dart';
import 'package:zai_x/modules/novel/detail/novel_detail_controller.dart';
import 'package:zai_x/widgets/net_image.dart';
import 'package:zai_x/widgets/status/app_error_widget.dart';
import 'package:zai_x/widgets/status/app_loadding_widget.dart';
import 'package:zai_x/widgets/custom_header.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:remixicon/remixicon.dart';
import 'package:zai_x/app/i18n.dart';

class NovelDetailPage extends StatefulWidget {
  final int id;
  const NovelDetailPage(this.id, {super.key});

  @override
  State<NovelDetailPage> createState() => _NovelDetailPageState();
}

class _NovelDetailPageState extends State<NovelDetailPage> {
  late final String _tag;
  late final NovelDetailControler controller;

  @override
  void initState() {
    super.initState();
    _tag = 'novel_detail_${widget.id}_${UniqueKey()}';
    controller = Get.put(NovelDetailControler(widget.id), tag: _tag);
  }

  @override
  void dispose() {
    if (Get.isRegistered<NovelDetailControler>(tag: _tag)) {
      Get.delete<NovelDetailControler>(tag: _tag);
    }
    super.dispose();
  }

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
          AppIconButton(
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
                  padding: EdgeInsets.zero,
                  children: [
                    AppResponsive.constrainScrollContent(
                      Padding(
                        padding: AppStyle.edgeInsetsA12,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildHeader(context),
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
                                      onTap: controller.read,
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
                      maxWidth: AppResponsive.listContentMaxWidth,
                    ),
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

  Widget _buildHeader(BuildContext context) {
    final detail = controller.detail.value;
    final metadata = detail.metadata.toList();
    // Some origins expose word count only through the stable top-level field.
    // Prefer their richer metadata field when present, and use this as fallback.
    if (detail.wordCount > 0 &&
        !metadata.any((field) => field.key == 'word_count')) {
      metadata.add(
        NovelMetadataField(
          key: 'word_count',
          label: 'Số chữ',
          type: 'number',
          value: detail.wordCount,
          unit: 'chữ',
        ),
      );
    }
    const hiddenMetadataKeys = {'chapter_count'};
    final visibleMetadata = metadata
        .where((field) => !hiddenMetadataKeys.contains(field.key))
        .toList();
    final compactMetadata =
        visibleMetadata.where((field) => field.type != 'long_text');
    final descriptions =
        visibleMetadata.where((field) => field.type == 'long_text');
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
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
                  if (compactMetadata.isNotEmpty) AppStyle.vGap8,
                  for (final field in compactMetadata)
                    _buildMetadataField(context, field),
                ],
              ),
            ),
          ],
        ),
        for (final field in descriptions) ...[
          AppStyle.vGap12,
          _buildDescription(context, field),
        ],
        AppStyle.vGap12,
        Divider(
          color: Colors.grey.withValues(alpha: .2),
          height: 1.0,
        ),
      ],
    );
  }

  Widget _buildMetadataTags(BuildContext context, NovelMetadataField field) {
    final rawTags = field.value;
    if (rawTags is! List) return const SizedBox.shrink();
    final tags = rawTags
        .map((tag) => tag.toString().trim())
        .where((tag) => tag.isNotEmpty)
        .toSet()
        .toList();
    if (tags.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Wrap(
        spacing: 5,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            '${field.label.ui}:',
            style: TextStyle(fontSize: 11, color: theme.hintColor),
          ),
          for (final tag in tags)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: .07),
                border: Border.all(
                  color: theme.colorScheme.primary.withValues(alpha: .16),
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                tag.i18n,
                style: TextStyle(
                  color: theme.colorScheme.primary,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMetadataField(BuildContext context, NovelMetadataField field) {
    final theme = Theme.of(context);
    final label = field.label.ui;
    if (field.type == 'tags') return _buildMetadataTags(context, field);
    final value = _formatMetadataValue(field);
    if (value.isEmpty) return const SizedBox.shrink();
    final valueWidget = Text(
      value.i18n,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.bodySmall?.copyWith(fontSize: 12.5),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$label: ',
              style: TextStyle(fontSize: 12, color: theme.hintColor)),
          Expanded(
            child: field.key == 'author'
                ? InkWell(
                    onTap: () => controller.toAuthorDetail(value),
                    child: valueWidget,
                  )
                : valueWidget,
          ),
        ],
      ),
    );
  }

  String _formatMetadataValue(NovelMetadataField field) {
    final raw = field.value;
    if (raw == null) return '';
    if (field.type == 'status') {
      switch (raw.toString().toLowerCase()) {
        case 'ongoing':
          return '连载'.ui;
        case 'completed':
          return '已完结'.ui;
        default:
          return raw.toString();
      }
    }
    if (field.type == 'date') {
      final date = raw is num
          ? DateTime.fromMillisecondsSinceEpoch(raw.toInt() * 1000)
          : DateTime.tryParse(raw.toString());
      if (date == null) return '';
      return DateFormat.yMMMd(AppI18n.locale.toString()).format(date.toLocal());
    }
    if (field.type == 'number' && raw is num) {
      final number =
          NumberFormat.decimalPattern(AppI18n.locale.toString()).format(raw);
      return '$number${field.unit == null ? '' : ' ${field.unit!.ui}'}';
    }
    if (raw is List) return raw.join(' · ');
    return raw.toString();
  }

  Widget _buildDescription(BuildContext context, NovelMetadataField field) {
    return Obx(() {
      final text = field.value?.toString().trim() ?? '';
      if (text.isEmpty) return const SizedBox.shrink();
      final expanded = controller.expandDescription.value;
      return GestureDetector(
        onTap: () => controller.expandDescription.value = !expanded,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              field.label.ui,
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).hintColor,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              text.i18n,
              style: const TextStyle(color: Colors.grey, fontSize: 14),
              maxLines: expanded ? null : 3,
              overflow: expanded ? TextOverflow.visible : TextOverflow.ellipsis,
            ),
          ],
        ),
      );
    });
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
              ),
            )
            .toList(),
      ),
    );
  }
}
