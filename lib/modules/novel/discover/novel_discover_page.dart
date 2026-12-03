import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zai_x/app/app_constant.dart';
import 'package:zai_x/app/app_style.dart';
import 'package:zai_x/app/i18n.dart';
import 'package:zai_x/models/novel/latest_model.dart';
import 'package:zai_x/modules/novel/discover/novel_discover_controller.dart';
import 'package:zai_x/routes/app_navigator.dart';
import 'package:zai_x/services/user_service.dart';
import 'package:zai_x/widgets/net_image.dart';
import 'package:zai_x/widgets/page_list_view.dart';

class NovelDiscoverPage extends StatelessWidget {
  final NovelDiscoverController controller;
  NovelDiscoverPage({super.key})
      : controller = Get.put(NovelDiscoverController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("发现".ui),
        actions: [
          IconButton(
            onPressed: AppNavigator.toNovelSearch,
            icon: const Icon(Icons.search),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildChannelBar(context),
          Obx(() => controller.channel.value == 'full'
              ? const SizedBox.shrink()
              : _buildSortBar(context)),
          Expanded(
            child: PageListView(
              pageController: controller,
              firstRefresh: true,
              showPageLoadding: true,
              loadingMessage: "加载中...".ui,
              separatorBuilder: (context, i) => Divider(
                endIndent: 12,
                indent: 12,
                color: Colors.grey.withValues(alpha: .2),
                height: 1,
              ),
              itemBuilder: (context, i) {
                final item = controller.list[i];
                return _buildItem(context, item, i);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChannelBar(BuildContext context) {
    final channels = const [
      ('male', '男频'),
      ('female', '女频'),
      ('full', '完本'),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Obx(
        () => Row(
          children: channels.map((entry) {
            final selected = controller.channel.value == entry.$1;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ChoiceChip(
                  label: Center(
                    child: Text(
                      entry.$2.ui,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  selected: selected,
                  showCheckmark: false,
                  onSelected: (_) => controller.selectChannel(entry.$1),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildSortBar(BuildContext context) {
    final sorts = const [
      (0, '新书推荐'),
      (1, '点击排行'),
      (2, '完本推荐'),
    ];
    return SizedBox(
      height: 40,
      child: Obx(
        () => ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          children: sorts.map((entry) {
            final selected = controller.sort.value == entry.$1;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(entry.$2.ui, style: const TextStyle(fontSize: 12)),
                selected: selected,
                showCheckmark: false,
                visualDensity: VisualDensity.compact,
                onSelected: (_) => controller.selectSort(entry.$1),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildItem(BuildContext context, NovelLatestModel item, int index) {
    final rankColor = index == 0
        ? const Color(0xFFE5A93B)
        : index == 1
            ? const Color(0xFF9AA4B2)
            : index == 2
                ? const Color(0xFFC47F4B)
                : null;
    final metaParts = [
      if ((item.authors ?? '').trim().isNotEmpty) item.authors!.trim(),
      if ((item.types ?? '').trim().isNotEmpty) item.types!.trim(),
    ];
    final synopsis = (item.synopsis ?? '').trim();

    return InkWell(
      onTap: () => AppNavigator.toNovelDetail(item.id),
      child: Padding(
        padding: AppStyle.edgeInsetsA12,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                NetImage(
                  item.cover ?? "",
                  width: 80,
                  height: 110,
                  borderRadius: 6,
                ),
                if (rankColor != null)
                  Positioned(
                    top: 4,
                    left: 4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: rankColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '#${index + 1}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                if ((item.status ?? '').isNotEmpty)
                  Positioned(
                    bottom: 4,
                    left: 4,
                    right: 4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 4, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        item.status!.i18n,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            AppStyle.hGap12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title.i18n,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      height: 1.25,
                    ),
                  ),
                  if (metaParts.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      metaParts.join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                  ],
                  if (synopsis.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      synopsis,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.color
                            ?.withValues(alpha: 0.78),
                        fontSize: 12.5,
                        height: 1.35,
                      ),
                    ),
                  ] else if ((item.lastName ?? '').isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      item.lastName!.i18n,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ],
              ),
            ),
            Obx(
              () => UserService.instance.subscribedNovelIds.contains(item.id)
                  ? IconButton(
                      icon: const Icon(Icons.favorite),
                      onPressed: () => UserService.instance.cancelSubscribe(
                        [item.id],
                        AppConstant.kTypeNovel,
                      ),
                    )
                  : IconButton(
                      icon: const Icon(Icons.favorite_border),
                      onPressed: () => UserService.instance.addSubscribe(
                        [item.id],
                        AppConstant.kTypeNovel,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
