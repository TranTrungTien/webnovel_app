import 'package:flutter/material.dart';
import 'package:zai_x/app/app_style.dart';
import 'package:zai_x/models/novel/recommend_model.dart';
import 'package:zai_x/modules/novel/home/recommend/novel_recommend_controller.dart';
import 'package:zai_x/services/app_settings_service.dart';
import 'package:zai_x/widgets/keep_alive_wrapper.dart';
import 'package:zai_x/widgets/net_image.dart';
import 'package:zai_x/widgets/page_list_view.dart';
import 'package:zai_x/widgets/refresh_until_widget.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:zai_x/widgets/recommendation_banner.dart';
import 'package:get/get.dart';
import 'package:zai_x/modules/comic/home/recommend/comic_recommend_view.dart';
import 'package:zai_x/app/i18n.dart';

class NovelRecommendView extends StatelessWidget {
  final NovelRecommendController controller;
  NovelRecommendView({super.key})
      : controller = Get.put(NovelRecommendController());

  @override
  Widget build(BuildContext context) {
    return KeepAliveWrapper(
      child: PageListView(
        pageController: controller,
        padding: AppStyle.edgeInsetsH12.copyWith(top: 10, bottom: 16),
        firstRefresh: true,
        loadMore: false,
        showPageLoadding: true,
        itemBuilder: (context, i) {
          var item = controller.list[i];
          final more = item.moreFeedId == null
              ? null
              : () => controller.openMore(item.moreFeedId!);

          if (item.layout == 'banner_carousel.v1') {
            return buildBanner(item);
          }

          if (item.layout == 'genre_chips.v1') {
            return buildCard(
              context,
              title: item.title,
              child: buildQuickPills(context, item.chips),
            );
          }

          if (item.layout == 'vertical_list.v1') {
            return buildCard(
              context,
              title: item.title,
              action: more == null ? null : buildShowMore(onTap: more),
              child: buildVerticalListView(item.data),
            );
          }

          if (item.layout == 'ranked_list.v1') {
            return buildCard(
              context,
              title: item.title,
              action: more == null ? null : buildShowMore(onTap: more),
              child: buildRankedListView(context, item.data),
            );
          }

          if (item.layout == 'two_column_grid.v1') {
            return buildCard(
              context,
              title: item.title,
              action: more == null ? null : buildShowMore(onTap: more),
              child: buildTwoColumnNovelGrid(context, item.data),
            );
          }

          if (item.layout == 'horizontal_cards.v1') {
            return buildCard(
              context,
              title: item.title,
              action: more == null ? null : buildShowMore(onTap: more),
              child: buildHorizontalCards(item.data),
            );
          }

          if (item.layout == 'three_column_grid.v1') {
            return buildCard(
              context,
              title: item.title,
              action: more == null ? null : buildShowMore(onTap: more),
              child: buildThreeColumnGridView(item.data),
            );
          }

          if (item.layout != null && item.layout!.isNotEmpty) {
            return buildCard(
              context,
              title: item.title,
              action: more == null ? null : buildShowMore(onTap: more),
              child: buildVerticalListView(item.data),
            );
          }

          // Tier 1: Hero Banner + Tier 2: Quick Action Pills
          if (item.layout == null && item.categoryId == 57) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                buildBanner(item),
                const SizedBox(height: 12),
                buildQuickPills(context, const []),
                const SizedBox(height: 6),
              ],
            );
          }

          // Tier 4: Ranked Horizontal Cards (#1 #2 #3) for Top Clicks
          if (item.layout == null && item.categoryId == 60) {
            return buildCard(
              context,
              title: item.title.toString(),
              action: buildShowMore(onTap: more ?? controller.toRank),
              child: buildRankedListView(context, item.data),
            );
          }

          // Tier 5: 2-Column Compact Feature Cards for Completed Novels
          if (item.layout == null && item.categoryId == 61) {
            return buildCard(
              context,
              title: item.title.toString(),
              action: buildShowMore(onTap: more ?? controller.toLatest),
              child: buildTwoColumnNovelGrid(context, item.data),
            );
          }

          // Tier 3 (Default): 3-Column Vertical Cover Grid for New Picks / Updates
          return buildCard(
            context,
            title: item.title.toString(),
            action: buildShowMore(onTap: more ?? controller.toLatest),
            child: buildThreeColumnGridView(item.data),
          );
        },
      ),
    );
  }

  Widget buildQuickPills(
    BuildContext context,
    List<HomeGenreChipModel> chips,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bg = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : theme.colorScheme.primary.withValues(alpha: 0.08);
    final fg = isDark ? Colors.white : theme.colorScheme.primary;

    final pills = chips.isNotEmpty
        ? chips
            .map((chip) => (
                  icon: Icons.auto_awesome_rounded,
                  label: chip.label,
                  onTap: () => controller.toSearch(keyword: chip.query),
                ))
            .toList()
        : <({IconData icon, String label, VoidCallback onTap})>[
            (
              icon: Icons.auto_awesome_rounded,
              label: "Huyền huyễn",
              onTap: () => controller.toSearch(keyword: "Huyền huyễn"),
            ),
            (
              icon: Icons.local_fire_department_rounded,
              label: "Tiên hiệp",
              onTap: () => controller.toSearch(keyword: "Tiên hiệp"),
            ),
            (
              icon: Icons.location_city_rounded,
              label: "Đô thị",
              onTap: () => controller.toSearch(keyword: "Đô thị"),
            ),
            (
              icon: Icons.rocket_launch_rounded,
              label: "Khoa huyễn",
              onTap: () => controller.toSearch(keyword: "Khoa huyễn"),
            ),
            (
              icon: Icons.theater_comedy_rounded,
              label: "Đồng nhân",
              onTap: () => controller.toSearch(keyword: "Đồng nhân"),
            ),
          ];

    if (pills.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 36,
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: pills.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (_, idx) {
            final p = pills[idx];
            return Material(
              color: bg,
              borderRadius: BorderRadius.circular(18),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: p.onTap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(p.icon, size: 16, color: fg),
                      const SizedBox(width: 6),
                      Text(
                        p.label,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: fg,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget buildCard(
    BuildContext context, {
    required Widget child,
    required String title,
    Widget? action,
  }) {
    return Padding(
      padding: AppStyle.edgeInsetsB8,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  title.i18n,
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.0,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              SizedBox(
                height: 44,
                child: action,
              ),
            ],
          ),
          child,
        ],
      ),
    );
  }

  Widget buildShowMore({required Function() onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Text(
            "查看更多".ui,
            style: const TextStyle(fontSize: 13, color: Colors.grey),
          ),
          const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
        ],
      ),
    );
  }

  Widget buildRefresh({required Future Function() onRefresh}) {
    return RefreshUntilWidget(onRefresh: onRefresh, text: "换一批".ui);
  }

  Widget buildBanner(NovelRecommendModel item) {
    return Obx(() => RecommendationBanner(
          images: item.data.map((entry) => entry.cover).toList(),
          titles: item.data.map((entry) => entry.title.i18n).toList(),
          autoplay: !AppSettingsService.instance.eInkMode.value,
          onSelected: (index) => controller.openDetail(item.data[index]),
        ));
  }

  /// Tier 3: Classic 3-column vertical cover grid
  Widget buildThreeColumnGridView(List<NovelRecommendItemModel> items) {
    return LayoutBuilder(builder: (context, box) {
      var count =
          ComicRecommendView.gridCount(box.maxWidth, 160, 3, items.length);
      return MasonryGridView.count(
        padding: EdgeInsets.zero,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: count,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        itemCount: items.length,
        itemBuilder: (_, i) {
          var item = items[i];
          return InkWell(
            onTap: () => controller.openDetail(item),
            borderRadius: AppStyle.radius4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: AppStyle.radius4,
                  child: AspectRatio(
                    aspectRatio: 27 / 36,
                    child: NetImage(
                      item.cover,
                      width: 270,
                      height: 360,
                    ),
                  ),
                ),
                AppStyle.vGap8,
                Text(
                  item.title.i18n,
                  maxLines: 2,
                  style: const TextStyle(
                    height: 1.2,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  (item.subTitle ?? item.status ?? '').i18n,
                  maxLines: 1,
                  style: const TextStyle(
                    height: 1.2,
                    fontSize: 11.5,
                    color: Colors.grey,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                AppStyle.vGap4,
              ],
            ),
          );
        },
      );
    });
  }

  Widget buildHorizontalCards(List<NovelRecommendItemModel> items) {
    return SizedBox(
      height: 190,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, index) {
          final item = items[index];
          return SizedBox(
            width: 118,
            child: InkWell(
              onTap: () => controller.openDetail(item),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: AppStyle.radius4,
                    child: AspectRatio(
                      aspectRatio: 27 / 36,
                      child: NetImage(item.cover, width: 118, height: 156),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.title.i18n,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, height: 1.2),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget buildVerticalListView(List<NovelRecommendItemModel> items) {
    return Column(
      children: [
        for (final item in items)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: ClipRRect(
              borderRadius: AppStyle.radius4,
              child: NetImage(item.cover, width: 48, height: 64),
            ),
            title: Text(item.title.i18n,
                maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text(item.subTitle ?? item.status ?? '',
                maxLines: 1, overflow: TextOverflow.ellipsis),
            onTap: () => controller.openDetail(item),
          ),
      ],
    );
  }

  /// Tier 4: Ranked horizontal list with #1/#2/#3 badges
  Widget buildRankedListView(
    BuildContext context,
    List<NovelRecommendItemModel> items,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardBg = isDark
        ? Colors.white.withValues(alpha: 0.04)
        : Colors.black.withValues(alpha: 0.025);
    final displayItems = items.take(5).toList();

    return Column(
      children: [
        for (var i = 0; i < displayItems.length; i++)
          Padding(
            padding:
                EdgeInsets.only(bottom: i == displayItems.length - 1 ? 4 : 10),
            child: Material(
              color: cardBg,
              borderRadius: BorderRadius.circular(10),
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => controller.openDetail(displayItems[i]),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Row(
                    children: [
                      Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: SizedBox(
                              width: 58,
                              height: 78,
                              child: NetImage(
                                displayItems[i].cover,
                                width: 120,
                                height: 160,
                              ),
                            ),
                          ),
                          Positioned(
                            top: 0,
                            left: 0,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: _rankBadgeColor(i),
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(6),
                                  bottomRight: Radius.circular(6),
                                ),
                              ),
                              child: Text(
                                "#${i + 1}",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              displayItems[i].title.i18n,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                                height: 1.25,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              (displayItems[i].subTitle ?? '').i18n,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                            if ((displayItems[i].status ?? '').isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primary
                                      .withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  displayItems[i].status!.i18n,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w500,
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: Colors.grey,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// Tier 5: 2-column compact horizontal cards for Completed Novels
  Widget buildTwoColumnNovelGrid(
    BuildContext context,
    List<NovelRecommendItemModel> items,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardBg = isDark
        ? Colors.white.withValues(alpha: 0.04)
        : Colors.black.withValues(alpha: 0.025);

    return LayoutBuilder(builder: (context, box) {
      final count =
          ComicRecommendView.gridCount(box.maxWidth, 240, 2, items.length);
      return MasonryGridView.count(
        padding: EdgeInsets.zero,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: count,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        itemCount: items.length,
        itemBuilder: (_, i) {
          final item = items[i];
          return Material(
            color: cardBg,
            borderRadius: BorderRadius.circular(8),
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => controller.openDetail(item),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: SizedBox(
                        width: 48,
                        height: 64,
                        child: NetImage(item.cover, width: 100, height: 134),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title.i18n,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            (item.subTitle ?? item.status ?? '').i18n,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    });
  }

  Color _rankBadgeColor(int index) {
    if (index == 0) return const Color(0xFFE5A100);
    if (index == 1) return const Color(0xFF8C97A8);
    if (index == 2) return const Color(0xFFC2733B);
    return Colors.black54;
  }
}
