import 'package:flutter/material.dart';
import 'package:zai_x/widgets/app_icon_button.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:remixicon/remixicon.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:zai_x/app/app_color.dart';
import 'package:zai_x/app/app_constant.dart';
import 'package:zai_x/app/app_style.dart';
import 'package:zai_x/app/dialog_utils.dart';
import 'package:zai_x/app/i18n.dart';
import 'package:zai_x/modules/novel/reader/novel_reader_controller.dart';
import 'package:zai_x/services/novel_font_service.dart';

/// Modal bottom sheets and font dialogs extracted from [NovelReaderController].
class NovelReaderSheets {
  NovelReaderSheets._();

  /// 显示设置
  static void showSettings(NovelReaderController controller) {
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
                      child: ListTile(
                        title: Text("阅读方向".ui),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            buildSelectedButton(
                              onTap: () {
                                controller
                                    .setDirection(ReaderDirection.kLeftToRight);
                              },
                              selected: controller
                                      .settings.novelReaderDirection.value ==
                                  ReaderDirection.kLeftToRight,
                              child: const Icon(Remix.arrow_right_line),
                            ),
                            AppStyle.hGap8,
                            buildSelectedButton(
                              onTap: () {
                                controller
                                    .setDirection(ReaderDirection.kRightToLeft);
                              },
                              selected: controller
                                      .settings.novelReaderDirection.value ==
                                  ReaderDirection.kRightToLeft,
                              child: const Icon(Remix.arrow_left_line),
                            ),
                            AppStyle.hGap8,
                            buildSelectedButton(
                              onTap: () {
                                controller
                                    .setDirection(ReaderDirection.kUpToDown);
                              },
                              selected: controller
                                      .settings.novelReaderDirection.value ==
                                  ReaderDirection.kUpToDown,
                              child: const Icon(Remix.arrow_down_line),
                            )
                          ],
                        ),
                      ),
                    ),
                    AppStyle.vGap12,
                    buildBGItem(
                      child: ListTile(
                        title: Text("阅读主题".ui),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: AppColor.novelThemes.keys
                              .map(
                                (e) => GestureDetector(
                                  onTap: () {
                                    controller.settings.setNovelReaderTheme(e);
                                  },
                                  child: Container(
                                    margin: AppStyle.edgeInsetsL8,
                                    height: 36,
                                    width: 36,
                                    decoration: BoxDecoration(
                                      color: AppColor.novelThemes[e]!.first,
                                      borderRadius: AppStyle.radius24,
                                    ),
                                    child: Visibility(
                                      visible: AppColor.novelThemes.keys
                                              .toList()
                                              .indexOf(e) ==
                                          controller
                                              .settings.novelReaderTheme.value,
                                      child: Icon(
                                        Icons.check,
                                        color: AppColor.novelThemes[e]!.last,
                                      ),
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ),
                    AppStyle.vGap12,
                    buildBGItem(
                      child: SwitchListTile(
                        value:
                            controller.settings.novelReaderLeftHandMode.value,
                        onChanged: (e) {
                          controller.settings.setNovelReaderLeftHandMode(e);
                        },
                        title: Text("操作反转".ui),
                        subtitle: Text("点击左侧下一页，右侧上一页".ui),
                      ),
                    ),
                    AppStyle.vGap12,
                    buildBGItem(
                      child: SwitchListTile(
                        value: controller.settings.novelReaderShowStatus.value,
                        onChanged: (e) {
                          controller.settings.setNovelReaderShowStatus(e);
                        },
                        title: Text("显示状态信息".ui),
                      ),
                    ),
                    AppStyle.vGap12,
                    buildBGItem(
                      child: SwitchListTile(
                        value:
                            controller.settings.novelReaderPageAnimation.value,
                        onChanged: (e) {
                          controller.settings.setNovelReaderPageAnimation(e);
                        },
                        title: Text("翻页动画".ui),
                      ),
                    ),
                    AppStyle.vGap12,
                    buildBGItem(
                      child: ListTile(
                        title: Text("字体大小".ui),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            OutlinedButton(
                              onPressed: () {
                                controller.settings.setNovelReaderFontSize(
                                  controller
                                          .settings.novelReaderFontSize.value +
                                      1,
                                );
                              },
                              child: const Icon(
                                Icons.add,
                                color: Colors.grey,
                              ),
                            ),
                            AppStyle.hGap12,
                            Text(
                                "${controller.settings.novelReaderFontSize.value}"),
                            AppStyle.hGap12,
                            OutlinedButton(
                              onPressed: () {
                                controller.settings.setNovelReaderFontSize(
                                  controller
                                          .settings.novelReaderFontSize.value -
                                      1,
                                );
                              },
                              child: const Icon(
                                Icons.remove,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    AppStyle.vGap12,
                    buildBGItem(
                      child: ListTile(
                        title: Text("字体".ui),
                        subtitle: Text(controller.settings.novelReaderFontName),
                        onTap: () => showFontDialog(controller),
                        trailing: const Icon(
                          Icons.chevron_right,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                    AppStyle.vGap12,
                    buildBGItem(
                      child: ListTile(
                        title: Text("行距".ui),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            OutlinedButton(
                              onPressed: () {
                                controller.settings.setNovelReaderLineSpacing(
                                  controller.settings.novelReaderLineSpacing
                                          .value +
                                      0.1,
                                );
                              },
                              child: const Icon(
                                Icons.add,
                                color: Colors.grey,
                              ),
                            ),
                            AppStyle.hGap12,
                            Text((controller
                                    .settings.novelReaderLineSpacing.value)
                                .toStringAsFixed(1)),
                            AppStyle.hGap12,
                            OutlinedButton(
                              onPressed: () {
                                controller.settings.setNovelReaderLineSpacing(
                                  controller.settings.novelReaderLineSpacing
                                          .value -
                                      0.1,
                                );
                              },
                              child: const Icon(
                                Icons.remove,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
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

  static void showFontDialog(NovelReaderController controller) {
    Get.dialog(
      Obx(
        () => SimpleDialog(
          title: Text("选择字体".ui),
          children: [
            RadioGroup<String>(
              groupValue: controller.settings.novelReaderFontPath.value,
              onChanged: (value) async {
                Get.back();
                await controller.settings.setNovelReaderFontPath(value ?? '');
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  RadioListTile<String>(
                    title: Text("系统默认".ui),
                    value: '',
                  ),
                  ...controller.settings.novelReaderFontPaths.map(
                    (path) => RadioListTile<String>(
                      title: Text(NovelFontService.instance.getFontName(path)),
                      controlAffinity: ListTileControlAffinity.leading,
                      secondary: AppIconButton(
                        tooltip: "删除字体".ui,
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => deleteFont(controller, path),
                      ),
                      value: path,
                    ),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.add),
              title: Text("导入字体".ui),
              onTap: () async {
                Get.back();
                try {
                  final path =
                      await NovelFontService.instance.pickAndInstallFont(
                    existingFontPaths: controller.settings.novelReaderFontPaths,
                  );
                  if (path != null) {
                    await controller.settings.addNovelReaderFontPath(path);
                  }
                } catch (e) {
                  SmartDialog.showToast(e.toString());
                }
              },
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

  /// 显示目录
  static void showMenu(NovelReaderController controller) {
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
                    title: Text(item.chapterName.i18n),
                    subtitle: Text(item.volumeName.i18n),
                    onTap: () {
                      controller.uploadHistory();
                      controller.chapterIndex.value = i;
                      controller.loadContent();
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

  static Future<void> deleteFont(
      NovelReaderController controller, String path) async {
    final fontName = NovelFontService.instance.getFontName(path);
    final result = await DialogUtils.showAlertDialog(
      "删除后需要重新导入才能再次使用。".ui,
      title: "删除字体「$fontName」？".ui,
      confirm: "删除".ui,
    );
    if (!result) {
      return;
    }
    try {
      await controller.settings.deleteNovelReaderFontPath(path);
      SmartDialog.showToast("删除成功".ui);
    } catch (e) {
      SmartDialog.showToast(e.toString());
    }
  }
}
