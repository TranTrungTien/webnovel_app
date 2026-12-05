import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';
import 'package:zai_x/widgets/app_icon_button.dart';
import 'package:get/get.dart';
import 'package:remixicon/remixicon.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:zai_x/app/app_constant.dart';
import 'package:zai_x/app/app_style.dart';
import 'package:zai_x/app/i18n.dart';
import 'package:zai_x/app/utils.dart';
import 'package:zai_x/modules/comic/reader/comic_reader_controller.dart';
import 'package:zai_x/modules/comic/reader/vertical_page_width.dart';
import 'package:zai_x/widgets/custom_header.dart';

/// Modal bottom sheets extracted from [ComicReaderController] to enforce SRP.
class ComicReaderSheets {
  ComicReaderSheets._();

  /// 显示目录
  static void showMenu(ComicReaderController controller) async {
    controller.setShowControls();
    showModalBottomSheet(
      context: Get.context!,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(12),
          topRight: Radius.circular(12),
        ),
      ),
      constraints: const BoxConstraints(
        maxWidth: 500,
      ),
      backgroundColor: AppStyle.darkTheme.scaffoldBackgroundColor,
      builder: (context) => Theme(
        data: AppStyle.darkTheme,
        child: Column(
          children: [
            ListTile(
              title: Text("目录(${controller.chapters.length})".ui),
              trailing: AppIconButton(
                onPressed: Get.back,
                icon: const Icon(Icons.close),
              ),
              contentPadding: AppStyle.edgeInsetsL12,
            ),
            Divider(
              height: 1.0,
              color: Colors.grey.withValues(alpha: .2),
            ),
            Expanded(
              child: ScrollablePositionedList.separated(
                initialScrollIndex: controller.chapterIndex.value,
                itemCount: controller.chapters.length,
                separatorBuilder: (_, i) => Divider(
                  indent: 12,
                  endIndent: 12,
                  height: 1.0,
                  color: Colors.grey.withValues(alpha: .2),
                ),
                itemBuilder: (_, i) {
                  var item = controller.chapters[i];
                  return ListTile(
                    selected: i == controller.chapterIndex.value,
                    title: Text(item.chapterTitle.i18n),
                    subtitle: item.updateTime != 0
                        ? Text(
                            "更新于${Utils.formatTimestampToDate(item.updateTime)}"
                                .ui)
                        : null,
                    onTap: () {
                      controller.chapterIndex.value = i;
                      controller.loadDetail();
                      Get.back();
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      routeSettings: const RouteSettings(name: "/modalBottomSheet"),
    );
  }

  /// 查看吐槽
  static void showComment(ComicReaderController controller) {
    if (!controller.supportsComments) return;
    controller.setShowControls();
    TextEditingController tucaoController = TextEditingController();
    showModalBottomSheet(
      context: Get.context!,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(12),
          topRight: Radius.circular(12),
        ),
      ),
      constraints: const BoxConstraints(
        maxWidth: 500,
      ),
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppStyle.darkTheme.scaffoldBackgroundColor,
      builder: (context) => Theme(
        data: AppStyle.darkTheme,
        child: Column(
          children: [
            ListTile(
              title: Text("吐槽(${controller.viewPoints.length})".ui),
              trailing: AppIconButton(
                onPressed: Get.back,
                icon: const Icon(Icons.close),
              ),
              contentPadding: AppStyle.edgeInsetsL12,
            ),
            Divider(
              height: 1.0,
              color: Colors.grey.withValues(alpha: .2),
            ),
            Expanded(
              child: EasyRefresh(
                header: paperPlaneHeader(),
                onRefresh: () async {
                  controller.loadViewPoints();
                },
                child: Obx(
                  () => controller.settings.comicReaderOldViewPoint.value
                      ? SingleChildScrollView(
                          child: Padding(
                            padding: AppStyle.edgeInsetsA12,
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children:
                                  controller.viewPoints.map<Widget>((item) {
                                return InkWell(
                                  onTap: () {
                                    // likeViewPoint(item);
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.blue,
                                      borderRadius: AppStyle.radius8,
                                    ),
                                    child: Text(
                                      item.content.i18n,
                                      style:
                                          const TextStyle(color: Colors.white),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: EdgeInsets.zero,
                          itemCount: controller.viewPoints.length,
                          separatorBuilder: (_, i) => Divider(
                            indent: 12,
                            endIndent: 12,
                            height: 1.0,
                            color: Colors.grey.withValues(alpha: .2),
                          ),
                          itemBuilder: (_, i) {
                            var item = controller.viewPoints[i];
                            return Padding(
                              padding: AppStyle.edgeInsetsA12
                                  .copyWith(top: 8, bottom: 8),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      item.content.i18n,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                  AppStyle.hGap12,
                                  // TextButton.icon(
                                  //   style: TextButton.styleFrom(
                                  //     tapTargetSize:
                                  //         MaterialTapTargetSize.shrinkWrap,
                                  //   ),
                                  //   onPressed: () {
                                  //     likeViewPoint(item);
                                  //   },
                                  //   icon: const Icon(
                                  //     Remix.thumb_up_line,
                                  //     size: 16,
                                  //   ),
                                  //   label: Obx(() => Text("${item.num.value}")),
                                  // ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ),
            ),
            Container(
              padding: AppStyle.edgeInsetsA8.copyWith(
                bottom: 8 + AppStyle.bottomBarHeight,
              ),
              child: TextField(
                controller: tucaoController,
                onSubmitted: (e) {
                  controller.sendViewPoint(e);
                },
                decoration: InputDecoration(
                  hintText: "发表吐槽".ui,
                  contentPadding: AppStyle.edgeInsetsH12,
                  border: const OutlineInputBorder(),
                  suffixIcon: TextButton(
                    onPressed: () {
                      controller.sendViewPoint(tucaoController.text);
                    },
                    child: Text("发布".ui),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      routeSettings: const RouteSettings(name: "/modalBottomSheet"),
    ).whenComplete(tucaoController.dispose);
  }

  /// 显示设置
  static void showSettings(ComicReaderController controller) {
    controller.setShowControls();

    showModalBottomSheet(
      context: Get.context!,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(12),
          topRight: Radius.circular(12),
        ),
      ),
      constraints: const BoxConstraints(
        maxWidth: 500,
      ),
      backgroundColor: AppStyle.darkTheme.scaffoldBackgroundColor,
      builder: (context) => Theme(
        data: AppStyle.darkTheme,
        child: Column(
          children: [
            ListTile(
              title: Text("设置".ui),
              trailing: AppIconButton(
                onPressed: Get.back,
                icon: const Icon(Icons.close),
              ),
              contentPadding: AppStyle.edgeInsetsL12,
            ),
            Expanded(
              child: Obx(
                () => ListView(
                  padding: AppStyle.edgeInsetsA12,
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('本作品阅读设置'.ui),
                      subtitle: Text('阅读方向、双页与封面设置仅用于这部作品'.ui),
                      trailing: TextButton(
                        onPressed: controller.preferences.value.isCustom
                            ? controller.resetPreferences
                            : null,
                        child: Text('恢复全局'.ui),
                      ),
                    ),
                    if (controller.settings.brightnessSupported) ...[
                      buildBGItem(
                        child: ListTile(
                          title: Row(
                            children: [
                              Text("屏幕亮度".ui),
                              const Spacer(),
                              AppIconButton(
                                tooltip: "跟随系统".ui,
                                onPressed: controller
                                    .settings.resetReaderBrightnessSetting,
                                icon: const Icon(Remix.refresh_line, size: 18),
                              ),
                            ],
                          ),
                          subtitle: Slider(
                            value: controller.settings.readerBrightness.value <
                                    0
                                ? 0.5
                                : controller.settings.readerBrightness.value,
                            min: 0.05,
                            max: 1.0,
                            onChanged: (e) {
                              controller.settings.setReaderBrightness(e);
                            },
                          ),
                        ),
                      ),
                      AppStyle.vGap12,
                    ],
                    buildBGItem(
                      child: SwitchListTile(
                        value: controller.settings.comicReaderHD.value,
                        onChanged: (e) {
                          controller.settings.setComicReaderHD(e);
                          controller.loadDetail();
                        },
                        title: Text("优先加载高清图".ui),
                        subtitle: Text("部分单行本可能未分页".ui),
                      ),
                    ),
                    //AppStyle.vGap12,
                    Visibility(
                      //条漫不允许修改阅读方向
                      visible: !controller.isLongComic,
                      child: Padding(
                        padding: AppStyle.edgeInsetsT12,
                        child: buildBGItem(
                          child: ListTile(
                            title: Text("阅读方向".ui),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                buildSelectedButton(
                                  onTap: () {
                                    controller.setDirection(
                                        ReaderDirection.kLeftToRight);
                                  },
                                  selected: controller.direction.value ==
                                      ReaderDirection.kLeftToRight,
                                  child: const Icon(Remix.arrow_right_line),
                                ),
                                AppStyle.hGap8,
                                buildSelectedButton(
                                  onTap: () {
                                    controller.setDirection(
                                        ReaderDirection.kRightToLeft);
                                  },
                                  selected: controller.direction.value ==
                                      ReaderDirection.kRightToLeft,
                                  child: const Icon(Remix.arrow_left_line),
                                ),
                                AppStyle.hGap8,
                                buildSelectedButton(
                                  onTap: () {
                                    controller.setDirection(
                                        ReaderDirection.kUpToDown);
                                  },
                                  selected: controller.direction.value ==
                                      ReaderDirection.kUpToDown,
                                  child: const Icon(Remix.arrow_down_line),
                                )
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Visibility(
                      //条漫、上下滚动不适用双页对开
                      visible: !controller.isLongComic &&
                          controller.direction.value !=
                              ReaderDirection.kUpToDown,
                      child: Padding(
                        padding: AppStyle.edgeInsetsT12,
                        child: buildBGItem(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ListTile(
                                title: Text("双页对开".ui),
                                subtitle: Text(
                                  controller.dualPageActive.value
                                      ? "当前：双页".ui
                                      : "当前：单页".ui,
                                  style: const TextStyle(fontSize: 12),
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    buildSelectedButton(
                                      onTap: () {
                                        controller.setDualPageMode(0);
                                      },
                                      selected: controller.dualPageMode == 0,
                                      child: Text("关闭".ui),
                                    ),
                                    AppStyle.hGap8,
                                    buildSelectedButton(
                                      onTap: () {
                                        controller.setDualPageMode(1);
                                      },
                                      selected: controller.dualPageMode == 1,
                                      child: Text("宽屏".ui),
                                    ),
                                    AppStyle.hGap8,
                                    buildSelectedButton(
                                      onTap: () {
                                        controller.setDualPageMode(2);
                                      },
                                      selected: controller.dualPageMode == 2,
                                      child: Text("总是".ui),
                                    ),
                                  ],
                                ),
                              ),
                              if (controller.dualPageMode != 0)
                                SwitchListTile(
                                  value: controller.coverAlone,
                                  onChanged: controller.setCoverAlone,
                                  title: Text("封面单独一页".ui),
                                  subtitle: Text(
                                    "第一页不与第二页并排显示".ui,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Visibility(
                      //条漫宽度只在上下滚动时生效
                      visible: controller.direction.value ==
                          ReaderDirection.kUpToDown,
                      child: Padding(
                        padding: AppStyle.edgeInsetsT12,
                        child: buildBGItem(
                          child: buildVerticalWidthSetting(controller),
                        ),
                      ),
                    ),
                    Visibility(
                      visible: controller.direction.value ==
                              ReaderDirection.kUpToDown &&
                          controller.externalSource == null,
                      child: Padding(
                        padding: AppStyle.edgeInsetsT12,
                        child: buildBGItem(
                          child: SwitchListTile(
                            value:
                                controller.settings.comicReaderContinuous.value,
                            onChanged: (e) {
                              controller.settings.setComicReaderContinuous(e);
                              controller.syncViewPointPages();
                              if (e) controller.maybePrefetchNextChapter();
                            },
                            title: Text("连续阅读".ui),
                            subtitle: Text(
                              "看到这话底部直接接上下一话".ui,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ),
                      ),
                    ),
                    AppStyle.vGap12,
                    buildBGItem(
                      child: SwitchListTile(
                        value:
                            controller.settings.comicReaderLeftHandMode.value,
                        onChanged: (e) {
                          controller.settings.setComicReaderLeftHandMode(e);
                        },
                        title: Text("操作反转".ui),
                        subtitle: Text("点击左侧下一页，右侧上一页".ui),
                      ),
                    ),
                    AppStyle.vGap12,
                    buildBGItem(
                      child: SwitchListTile(
                        value: controller.settings.comicReaderFullScreen.value,
                        onChanged: (e) {
                          controller.settings.setComicReaderFullScreen(e);
                          if (e) {
                            controller.setFull();
                          } else {
                            controller.exitFull();
                          }
                        },
                        title: Text("全屏阅读".ui),
                      ),
                    ),
                    AppStyle.vGap12,
                    buildBGItem(
                      child: SwitchListTile(
                        value: controller.settings.comicReaderShowStatus.value,
                        onChanged: (e) {
                          controller.settings.setComicReaderShowStatus(e);
                        },
                        title: Text("显示状态信息".ui),
                      ),
                    ),
                    AppStyle.vGap12,
                    if (controller.supportsComments)
                      buildBGItem(
                        child: SwitchListTile(
                          value: controller
                              .settings.comicReaderShowViewPoint.value,
                          onChanged: (e) {
                            controller.settings.setComicReaderShowViewPoint(e);
                            controller.syncViewPointPages();
                          },
                          title: Text("显示吐槽".ui),
                        ),
                      ),
                    // AppStyle.vGap12,
                    // buildBGItem(
                    //   child: SwitchListTile(
                    //     value: controller.settings.comicReaderOldViewPoint.value,
                    //     onChanged: (e) {
                    //       controller.settings.setComicReaderOldViewPoint(e);
                    //     },
                    //     title: const Text("旧板吐槽"),
                    //   ),
                    // ),
                    AppStyle.vGap12,
                    buildBGItem(
                      child: SwitchListTile(
                        value:
                            controller.settings.comicReaderPageAnimation.value,
                        onChanged: (e) {
                          controller.settings.setComicReaderPageAnimation(e);
                        },
                        title: Text("翻页动画".ui),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget buildBGItem({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: AppStyle.radius8,
        color: AppStyle.darkTheme.cardColor,
      ),
      child: child,
    );
  }

  static Widget buildSelectedButton(
      {required Widget child, bool selected = false, Function()? onTap}) {
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        foregroundColor: selected ? Colors.blue : Colors.grey,
        side: BorderSide(
          color: selected ? Colors.blue : Colors.grey,
        ),
      ),
      onPressed: onTap,
      child: child,
    );
  }

  /// 条漫宽度：方形折叠屏展开或平板上，收窄图片让一屏看到更多内容。
  /// 两侧空白仍在滚动列表内，与系统的「16:9 显示」不同，空白处也能滑动。
  static Widget buildVerticalWidthSetting(ComicReaderController controller) {
    final mode = controller.settings.comicReaderVerticalWidthMode.value;
    final percent = controller.settings.comicReaderVerticalWidthPercent.value
        .clamp(kVerticalPageWidthMinPercent, kVerticalPageWidthMaxPercent);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          title: Text("条漫宽度".ui),
          subtitle: Text(
            "两侧空白也能滑动".ui,
            style: const TextStyle(fontSize: 12),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              buildSelectedButton(
                onTap: () => controller.settings
                    .setComicReaderVerticalWidthMode(
                        VerticalPageWidthMode.kFull),
                selected: mode == VerticalPageWidthMode.kFull,
                child: Text("铺满".ui),
              ),
              AppStyle.hGap8,
              buildSelectedButton(
                onTap: () => controller.settings
                    .setComicReaderVerticalWidthMode(
                        VerticalPageWidthMode.kAuto),
                selected: mode == VerticalPageWidthMode.kAuto,
                child: Text("自动".ui),
              ),
              AppStyle.hGap8,
              buildSelectedButton(
                onTap: () => controller.settings
                    .setComicReaderVerticalWidthMode(
                        VerticalPageWidthMode.kCustom),
                selected: mode == VerticalPageWidthMode.kCustom,
                child: Text("自定义".ui),
              ),
            ],
          ),
        ),
        if (mode == VerticalPageWidthMode.kAuto)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "直板手机铺满；方形折叠屏展开、平板或横屏时收窄到 16:9 的宽度".ui,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ),
          ),
        if (mode == VerticalPageWidthMode.kCustom)
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 16, 4),
            child: Row(
              children: [
                Expanded(
                  child: Slider(
                    value: percent.toDouble(),
                    min: kVerticalPageWidthMinPercent.toDouble(),
                    max: kVerticalPageWidthMaxPercent.toDouble(),
                    divisions: (kVerticalPageWidthMaxPercent -
                            kVerticalPageWidthMinPercent) ~/
                        5,
                    label: "$percent%",
                    onChanged: (e) => controller.settings
                        .setComicReaderVerticalWidthPercent(e.round()),
                  ),
                ),
                SizedBox(
                  width: 44,
                  child: Text(
                    "$percent%",
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
