import 'package:flutter/material.dart';
import 'package:zai_x/widgets/app_icon_button.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:zai_x/app/app_constant.dart';
import 'package:zai_x/app/app_style.dart';
import 'package:zai_x/app/responsive.dart';
import 'package:zai_x/app/i18n.dart';
import 'package:zai_x/models/novel/latest_model.dart';
import 'package:zai_x/modules/novel/discover/novel_discover_controller.dart';
import 'package:zai_x/routes/app_navigator.dart';
import 'package:zai_x/services/user_service.dart';
import 'package:zai_x/widgets/net_image.dart';
import 'package:zai_x/widgets/page_list_view.dart';
import 'package:zai_x/widgets/status/app_loadding_widget.dart';
import 'package:zai_x/widgets/novel_source_badge.dart';

class NovelDiscoverPage extends StatelessWidget {
  final NovelDiscoverController controller;
  NovelDiscoverPage({super.key})
      : controller = Get.put(NovelDiscoverController());

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark
          ? SystemUiOverlayStyle.light.copyWith(
              systemNavigationBarColor: Colors.transparent,
            )
          : SystemUiOverlayStyle.dark.copyWith(
              systemNavigationBarColor: Colors.transparent,
            ),
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _buildHeader(context, theme, isDark),
              _buildChannelSegmentedControl(context, theme, isDark),
              _buildSortAndLayoutBar(context, theme, isDark),
              Expanded(
                child: Obx(() {
                  final gridMode = controller.isGridMode.value;
                  if (gridMode) {
                    return LayoutBuilder(builder: (context, constraints) {
                      final boundedWidth = constraints.maxWidth <
                              AppResponsive.listContentMaxWidth
                          ? constraints.maxWidth
                          : AppResponsive.listContentMaxWidth;
                      final columns = AppResponsive.gridColumns(
                        boundedWidth - 24,
                        minTileWidth: 160,
                        spacing: 10,
                        minColumns: 2,
                        maxColumns: 8,
                      );
                      return PageListView(
                        pageController: controller,
                        padding: const EdgeInsets.fromLTRB(12, 6, 12, 16),
                        firstRefresh: true,
                        enableRefresh: false,
                        loadMore: false,
                        showPageLoadding: true,
                        loadingMessage: "加载中...".ui,
                        trailing: _buildLoadMoreButton(),
                        itemBuilder: (context, i) {
                          if (i % columns != 0) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (var column = 0;
                                    column < columns;
                                    column++) ...[
                                  if (column > 0) const SizedBox(width: 10),
                                  Expanded(
                                    child: i + column < controller.list.length
                                        ? _buildGridCard(
                                            context,
                                            theme,
                                            isDark,
                                            controller.list[i + column],
                                            i + column,
                                          )
                                        : const SizedBox.shrink(),
                                  ),
                                ],
                              ],
                            ),
                          );
                        },
                      );
                    });
                  }

                  return PageListView(
                    pageController: controller,
                    padding: const EdgeInsets.fromLTRB(12, 6, 12, 16),
                    firstRefresh: true,
                    enableRefresh: false,
                    loadMore: false,
                    showPageLoadding: true,
                    loadingMessage: "加载中...".ui,
                    trailing: _buildLoadMoreButton(),
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final item = controller.list[i];
                      return _buildListCard(context, theme, isDark, item, i);
                    },
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadMoreButton() {
    return Obx(() {
      if (!controller.canLoadMore.value) return const SizedBox.shrink();
      final loading = controller.loadingMore.value;
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: TextButton.icon(
            onPressed: loading ? null : controller.loadMoreFromButton,
            icon: loading
                ? const AppLoaddingWidget.compact()
                : const Icon(Icons.expand_more_rounded),
            label: Text(loading ? "加载中".ui : "加载更多".ui),
          ),
        ),
      );
    });
  }

  Widget _buildHeader(BuildContext context, ThemeData theme, bool isDark) {
    final pillColor = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.05);
    final hintColor = isDark ? Colors.white60 : Colors.black54;

    return AppResponsive.constrainWidth(
      Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
        child: Row(
          children: [
            Text(
              "发现".ui,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Material(
                color: pillColor,
                borderRadius: BorderRadius.circular(20),
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: AppNavigator.toNovelSearch,
                  child: SizedBox(
                    height: 36,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        children: [
                          Icon(Icons.search_rounded,
                              size: 18, color: hintColor),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              "搜索小说、作者或粘贴链接...".ui,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style:
                                  TextStyle(fontSize: 12.5, color: hintColor),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      maxWidth: AppResponsive.listContentMaxWidth,
    );
  }

  Widget _buildChannelSegmentedControl(
    BuildContext context,
    ThemeData theme,
    bool isDark,
  ) {
    final trackColor = isDark
        ? Colors.white.withValues(alpha: 0.07)
        : Colors.black.withValues(alpha: 0.045);

    return Obx(() {
      final channels = controller.channelOptions;
      if (channels.length < 2) return const SizedBox.shrink();
      return AppResponsive.constrainWidth(
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 2, 12, 6),
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: trackColor,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: channels.map((option) {
                final selected = controller.channel.value == option.id;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => controller.selectChannel(option.id),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOut,
                      height: 36,
                      decoration: BoxDecoration(
                        color: selected
                            ? theme.colorScheme.primary
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: selected
                            ? [
                                BoxShadow(
                                  color: theme.colorScheme.primary
                                      .withValues(alpha: 0.25),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ]
                            : null,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _channelIcon(option.id),
                            size: 16,
                            color: selected
                                ? theme.colorScheme.onPrimary
                                : (isDark ? Colors.white70 : Colors.black54),
                          ),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              option.label.ui,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: selected
                                    ? FontWeight.bold
                                    : FontWeight.w500,
                                color: selected
                                    ? theme.colorScheme.onPrimary
                                    : (isDark
                                        ? Colors.white70
                                        : Colors.black87),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        maxWidth: AppResponsive.listContentMaxWidth,
      );
    });
  }

  IconData _channelIcon(String id) {
    return switch (id) {
      'male' => Icons.male_rounded,
      'female' => Icons.female_rounded,
      'completed' || 'full' => Icons.verified_rounded,
      _ => Icons.explore_rounded,
    };
  }

  Widget _buildSortAndLayoutBar(
    BuildContext context,
    ThemeData theme,
    bool isDark,
  ) {
    return AppResponsive.constrainWidth(
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 2, 8, 6),
        child: Row(
          children: [
            Expanded(
              child: Obx(() {
                final sorts = controller.sortOptions;
                if (sorts.length < 2) return const SizedBox.shrink();
                return SizedBox(
                  height: 32,
                  child: ScrollConfiguration(
                    behavior: ScrollConfiguration.of(context)
                        .copyWith(scrollbars: false),
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: sorts.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (_, idx) {
                        final entry = sorts[idx];
                        final selected = controller.sort.value == entry.id;
                        final bg = selected
                            ? theme.colorScheme.primary.withValues(alpha: 0.14)
                            : (isDark
                                ? Colors.white.withValues(alpha: 0.06)
                                : Colors.black.withValues(alpha: 0.04));
                        final fg = selected
                            ? theme.colorScheme.primary
                            : (isDark ? Colors.white70 : Colors.black87);

                        return Material(
                          color: bg,
                          borderRadius: BorderRadius.circular(16),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () => controller.selectSort(entry.id),
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              child: Center(
                                child: Text(
                                  entry.label.ui,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: selected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: fg,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                );
              }),
            ),
            Obx(
              () => AppIconButton(
                visualDensity: VisualDensity.compact,
                tooltip:
                    controller.isGridMode.value ? "List view" : "Grid view",
                onPressed: controller.toggleLayoutMode,
                icon: Icon(
                  controller.isGridMode.value
                      ? Icons.view_agenda_outlined
                      : Icons.grid_view_rounded,
                  size: 20,
                  color: isDark ? Colors.white70 : Colors.black54,
                ),
              ),
            ),
          ],
        ),
      ),
      maxWidth: AppResponsive.listContentMaxWidth,
    );
  }

  Widget _buildListCard(
    BuildContext context,
    ThemeData theme,
    bool isDark,
    NovelLatestModel item,
    int index,
  ) {
    final rankColor = _rankColor(index);
    final cardBg =
        isDark ? Colors.white.withValues(alpha: 0.05) : theme.cardColor;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.06);

    final tags = (item.types ?? '')
        .split('/')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .take(2)
        .toList();
    final synopsis = (item.synopsis ?? '').trim();

    return Material(
      color: cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: borderColor, width: 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => AppNavigator.toNovelDetail(item.id),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCoverWithBadges(item, index, rankColor,
                  width: 76, height: 104),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            item.title.i18n,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              height: 1.25,
                            ),
                          ),
                        ),
                        _buildFavoriteButton(item.id, theme),
                      ],
                    ),
                    if ((item.authors ?? '').trim().isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Icon(
                            Icons.person_outline_rounded,
                            size: 13.5,
                            color: Colors.grey.shade500,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              item.authors!.trim(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (tags.isNotEmpty ||
                        item.metadata
                            .any((field) => field.key == 'source_site')) ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          NovelSourceBadge(
                              fields: item.metadata, compact: true),
                          ...tags.map(
                            (tag) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary
                                    .withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                tag.i18n,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (synopsis.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        synopsis,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: theme.textTheme.bodySmall?.color
                              ?.withValues(alpha: 0.78),
                          fontSize: 12,
                          height: 1.35,
                        ),
                      ),
                    ] else if ((item.lastName ?? '').isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            Icons.menu_book_rounded,
                            size: 13,
                            color: Colors.grey.shade500,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              item.lastName!.i18n,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGridCard(
    BuildContext context,
    ThemeData theme,
    bool isDark,
    NovelLatestModel item,
    int index,
  ) {
    final rankColor = _rankColor(index);
    final cardBg =
        isDark ? Colors.white.withValues(alpha: 0.05) : theme.cardColor;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.06);

    return Material(
      color: cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: borderColor, width: 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => AppNavigator.toNovelDetail(item.id),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 27 / 36,
                child: _buildCoverWithBadges(item, index, rankColor),
              ),
              AppStyle.vGap8,
              Text(
                item.title.i18n,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  height: 1.25,
                ),
              ),
              if (item.metadata.any((field) => field.key == 'source_site')) ...[
                AppStyle.vGap4,
                NovelSourceBadge(fields: item.metadata, compact: true),
              ],
              const SizedBox(height: 3),
              Text(
                (item.authors ?? item.types ?? '').trim(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11.5, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCoverWithBadges(
    NovelLatestModel item,
    int index,
    Color? rankColor, {
    double? width,
    double? height,
  }) {
    return Stack(
      fit: width == null ? StackFit.expand : StackFit.loose,
      children: [
        NetImage(
          item.cover ?? "",
          width: width ?? 240,
          height: height ?? 320,
          borderRadius: 8,
        ),
        if (rankColor != null)
          Positioned(
            top: 0,
            left: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: rankColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(8),
                  bottomRight: Radius.circular(8),
                ),
              ),
              child: Text(
                '#${index + 1}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10.5,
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
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.62),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Text(
                item.status!.i18n,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildFavoriteButton(int novelId, ThemeData theme) {
    return Obx(() {
      final isSub = UserService.instance.subscribedNovelIds.contains(novelId);
      return InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => isSub
            ? UserService.instance
                .cancelSubscribe([novelId], AppConstant.kTypeNovel)
            : UserService.instance
                .addSubscribe([novelId], AppConstant.kTypeNovel),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Icon(
            isSub ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            size: 20,
            color: isSub ? Colors.redAccent : Colors.grey.shade500,
          ),
        ),
      );
    });
  }

  Color? _rankColor(int index) {
    if (index == 0) return const Color(0xFFE5A93B);
    if (index == 1) return const Color(0xFF9AA4B2);
    if (index == 2) return const Color(0xFFC47F4B);
    return null;
  }
}
