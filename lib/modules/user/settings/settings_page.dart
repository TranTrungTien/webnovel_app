import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:zai_x/app/app_color.dart';
import 'package:zai_x/app/app_style.dart';
import 'package:zai_x/modules/user/settings/settings_controller.dart';
import 'package:get/get.dart';
import 'package:remixicon/remixicon.dart';
import 'package:zai_x/app/i18n.dart';
import 'package:zai_x/services/comic_index/comic_index_service.dart';
import 'package:zai_x/services/notification_service.dart';
import 'package:zai_x/services/subscribe_notify_scheduler.dart';

class SettingsPage extends StatelessWidget {
  final int index;
  SettingsPage({required this.index, super.key});
  final controller = Get.put<SettingsController>(SettingsController());

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      initialIndex: index,
      child: Scaffold(
        appBar: AppBar(
          title: Container(
            alignment: Alignment.center,
            padding: EdgeInsets.only(right: 56),
            child: TabBar(
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              indicatorSize: TabBarIndicatorSize.label,
              indicatorColor: Theme.of(context).colorScheme.primary,
              labelColor: Theme.of(context).colorScheme.primary,
              unselectedLabelColor:
                  Get.isDarkMode ? Colors.white70 : Colors.black87,
              tabs: [
                Tab(text: "常规".ui),
                Tab(text: "漫画".ui),
                Tab(text: "小说".ui),
                Tab(text: "下载".ui),
              ],
            ),
          ),
        ),
        body: TabBarView(
          children: [
            buildGeneralSettings(),
            buildComicSettings(),
            buildNovelSettings(),
            buildDownloadSettings(),
          ],
        ),
      ),
    );
  }

  Widget buildGeneralSettings() {
    return Obx(
      () => ListView(
        padding: AppStyle.edgeInsetsA12,
        children: [
          ListTile(
            title: Text("清除图片缓存".ui),
            subtitle: Text(controller.imageCacheSize.value.ui),
            trailing: OutlinedButton(
              onPressed: () {
                controller.cleanImageCache();
              },
              child: Text("清除".ui),
            ),
          ),
          ListTile(
            title: Text("清除小说缓存".ui),
            subtitle: Text(controller.novelCacheSize.value.ui),
            trailing: OutlinedButton(
              onPressed: () {},
              child: Text("清除".ui),
            ),
          ),
          // SwitchListTile(
          //   value: controller.settings.comicSearchUseWebApi.value,
          //   onChanged: (e) {
          //     controller.settings.setComicSearchUseWebApi(e);
          //   },
          //   title: const Text("使用Web接口搜索漫画"),
          //   subtitle: const Text("开启后可以搜索到更多漫画"),
          // ),
          ListTile(
            title: Text("界面语言".ui),
            subtitle: Text(controller.settings.languageName),
            onTap: () {
              controller.settings.changeLanguage();
            },
          ),
          if (SubscribeNotifyScheduler.platformSupported) ...[
            SwitchListTile(
              value: controller.settings.subscribeNotify.value,
              onChanged: (e) {
                controller.setSubscribeNotify(e);
              },
              title: Text("订阅更新提醒".ui),
              subtitle: Text("订阅的漫画有新话时发送通知，需要登录".ui),
            ),
            if (controller.settings.subscribeNotify.value) ...[
              ListTile(
                title: Text("检查间隔".ui),
                subtitle: Slider(
                  value:
                      controller.settings.subscribeNotifyHours.value.toDouble(),
                  min: 1,
                  max: 24,
                  divisions: 23,
                  label:
                      "${controller.settings.subscribeNotifyHours.value} 小时".ui,
                  onChanged: (e) {
                    controller.setSubscribeNotifyHours(e.toInt());
                  },
                ),
                trailing: Text(
                  "${controller.settings.subscribeNotifyHours.value} 小时".ui,
                ),
              ),
              ListTile(
                title: Text("立即检查".ui),
                subtitle: Text("马上跑一次检查，用来确认通知是否正常".ui),
                trailing: OutlinedButton(
                  onPressed: controller.checkSubscribeUpdateNow,
                  child: Text("检查".ui),
                ),
              ),
            ],
          ],
          if (AppNotification.supported)
            SwitchListTile(
              value: controller.settings.signInNotify.value,
              onChanged: (e) {
                controller.setSignInNotify(e);
              },
              title: Text("签到结果通知".ui),
              subtitle: Text("每日自动签到完成后通知结果，一天只提醒一次".ui),
            ),
          SwitchListTile(
            value: controller.settings.eInkMode.value,
            onChanged: (e) {
              controller.settings.setEInkMode(e);
            },
            title: Text("E-Ink 模式".ui),
            subtitle: Text("关闭翻页动画和首页轮播，开启音量键翻页".ui),
          ),
          SwitchListTile(
            value: controller.settings.useSystemFontSize.value,
            onChanged: (e) {
              controller.settings.setUseSystemFontSize(e);
            },
            title: Text("字体大小跟随系统".ui),
            subtitle: Text("开启可能会有布局错乱".ui),
          ),
          SwitchListTile(
            value: controller.settings.collectHideComic.value,
            onChanged: (e) {
              controller.settings.setCollectHideComic(e);
            },
            title: Text("自动收藏神隐漫画".ui),
            subtitle: Text("浏览神隐漫画时自动添加到本机收藏".ui),
          ),
          SwitchListTile(
            value: controller.settings.readerVolumeKeyTurnPage.value,
            onChanged: (e) {
              controller.settings.setReaderVolumeKeyTurnPage(e);
            },
            title: Text("音量键翻页".ui),
          ),
          SwitchListTile(
            value: controller.settings.readerKeepScreenOn.value,
            onChanged: (e) {
              controller.settings.setReaderKeepScreenOn(e);
            },
            title: Text("阅读时保持屏幕常亮".ui),
            subtitle: Text("看漫画/小说时屏幕不自动熄灭".ui),
          ),
        ],
      ),
    );
  }

  Widget buildComicSettings() {
    final comicIndex = ComicIndexService.instance;
    if (comicIndex.info.value == null) {
      unawaited(comicIndex.loadInfo());
    }
    return Obx(
      () => ListView(
        padding: AppStyle.edgeInsetsA12,
        children: [
          SwitchListTile(
            value: comicIndex.enabled.value,
            onChanged: comicIndex.setEnabled,
            title: Text("搜索时补上官方未收录的作品".ui),
            subtitle: Text("用每日更新的本地漫画索引，找出神隐、下架等官方搜索不会返回的作品".ui),
          ),
          _buildComicIndexTile(comicIndex),
          SwitchListTile(
            value: controller.settings.comicReaderHD.value,
            onChanged: (e) {
              controller.settings.setComicReaderHD(e);
            },
            title: Text("优先加载高清图".ui),
            subtitle: Text("部分单行本可能未分页".ui),
          ),
          ListTile(
            title: Text("阅读方向".ui),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                buildSelectedButton(
                  onTap: () {
                    controller.settings.setComicReaderDirection(0);
                  },
                  selected: controller.settings.comicReaderDirection.value == 0,
                  child: const Icon(Remix.arrow_right_line),
                ),
                AppStyle.hGap8,
                buildSelectedButton(
                  onTap: () {
                    controller.settings.setComicReaderDirection(2);
                  },
                  selected: controller.settings.comicReaderDirection.value == 2,
                  child: const Icon(Remix.arrow_left_line),
                ),
                AppStyle.hGap8,
                buildSelectedButton(
                  onTap: () {
                    controller.settings.setComicReaderDirection(1);
                  },
                  selected: controller.settings.comicReaderDirection.value == 1,
                  child: const Icon(Remix.arrow_down_line),
                )
              ],
            ),
          ),
          SwitchListTile(
            value: controller.settings.comicReaderLeftHandMode.value,
            onChanged: (e) {
              controller.settings.setComicReaderLeftHandMode(e);
            },
            title: Text("操作反转".ui),
            subtitle: Text("点击左侧下一页，右侧上一页".ui),
          ),
          ListTile(
            title: Text("翻页触控区宽度".ui),
            subtitle: Text("左右两侧各占屏宽比例，点击中间区域呼出菜单".ui),
            trailing: Text(
              "${controller.settings.comicReaderTapZone.value}%",
              style: const TextStyle(fontSize: 14),
            ),
          ),
          Slider(
            value: controller.settings.comicReaderTapZone.value.toDouble(),
            min: 5,
            max: 40,
            divisions: 35,
            label: "${controller.settings.comicReaderTapZone.value}%",
            onChanged: (e) {
              controller.settings.setComicReaderTapZone(e.round());
            },
          ),
          SwitchListTile(
            value: controller.settings.comicReaderFullScreen.value,
            onChanged: (e) {
              controller.settings.setComicReaderFullScreen(e);
            },
            title: Text("全屏阅读".ui),
          ),
          SwitchListTile(
            value: controller.settings.comicReaderShowStatus.value,
            onChanged: (e) {
              controller.settings.setComicReaderShowStatus(e);
            },
            title: Text("显示状态信息".ui),
          ),
          SwitchListTile(
            value: controller.settings.comicReaderShowViewPoint.value,
            onChanged: (e) {
              controller.settings.setComicReaderShowViewPoint(e);
            },
            title: Text("显示吐槽".ui),
          ),
          SwitchListTile(
            value: controller.settings.comicReaderOldViewPoint.value,
            onChanged: (e) {
              controller.settings.setComicReaderOldViewPoint(e);
            },
            title: Text("旧版吐槽".ui),
          ),
          SwitchListTile(
            value: controller.settings.comicReaderPageAnimation.value,
            onChanged: (e) {
              controller.settings.setComicReaderPageAnimation(e);
            },
            title: Text("翻页动画".ui),
          ),
        ],
      ),
    );
  }

  Widget buildNovelSettings() {
    return Obx(
      () => ListView(
        padding: AppStyle.edgeInsetsA12,
        children: [
          ListTile(
            title: Text("阅读方向".ui),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                buildSelectedButton(
                  onTap: () {
                    controller.settings.setNovelReaderDirection(0);
                  },
                  selected: controller.settings.novelReaderDirection.value == 0,
                  child: const Icon(Remix.arrow_right_line),
                ),
                AppStyle.hGap8,
                buildSelectedButton(
                  onTap: () {
                    controller.settings.setNovelReaderDirection(2);
                  },
                  selected: controller.settings.novelReaderDirection.value == 2,
                  child: const Icon(Remix.arrow_left_line),
                ),
                AppStyle.hGap8,
                buildSelectedButton(
                  onTap: () {
                    controller.settings.setNovelReaderDirection(1);
                  },
                  selected: controller.settings.novelReaderDirection.value == 1,
                  child: const Icon(Remix.arrow_down_line),
                )
              ],
            ),
          ),
          SwitchListTile(
            value: controller.settings.novelReaderLeftHandMode.value,
            onChanged: (e) {
              controller.settings.setNovelReaderLeftHandMode(e);
            },
            title: Text("操作反转".ui),
            subtitle: Text("点击左侧下一页，右侧上一页".ui),
          ),
          // SwitchListTile(
          //   value: settings.novelReaderFullScreen.value,
          //   onChanged: (e) {
          //     settings.setNovelReaderFullScreen(e);
          //   },
          //   title: const Text("全屏阅读"),
          // ),
          SwitchListTile(
            value: controller.settings.novelReaderShowStatus.value,
            onChanged: (e) {
              controller.settings.setNovelReaderShowStatus(e);
            },
            title: Text("显示状态信息".ui),
          ),
          SwitchListTile(
            value: controller.settings.novelReaderPageAnimation.value,
            onChanged: (e) {
              controller.settings.setNovelReaderPageAnimation(e);
            },
            title: Text("翻页动画".ui),
          ),
          ListTile(
            title: Text("字体大小".ui),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                OutlinedButton(
                  onPressed: () {
                    controller.settings.setNovelReaderFontSize(
                      controller.settings.novelReaderFontSize.value + 1,
                    );
                  },
                  child: const Icon(
                    Icons.add,
                    color: Colors.grey,
                  ),
                ),
                AppStyle.hGap12,
                Text("${controller.settings.novelReaderFontSize.value}"),
                AppStyle.hGap12,
                OutlinedButton(
                  onPressed: () {
                    controller.settings.setNovelReaderFontSize(
                      controller.settings.novelReaderFontSize.value - 1,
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
          ListTile(
            title: Text("字体".ui),
            subtitle: Text(controller.settings.novelReaderFontName),
            onTap: controller.showNovelReaderFontDialog,
            trailing: const Icon(
              Icons.chevron_right,
              color: Colors.grey,
            ),
          ),
          ListTile(
            title: Text("行距".ui),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                OutlinedButton(
                  onPressed: () {
                    controller.settings.setNovelReaderLineSpacing(
                      controller.settings.novelReaderLineSpacing.value + 0.1,
                    );
                  },
                  child: const Icon(
                    Icons.add,
                    color: Colors.grey,
                  ),
                ),
                AppStyle.hGap12,
                Text((controller.settings.novelReaderLineSpacing.value)
                    .toStringAsFixed(1)),
                AppStyle.hGap12,
                OutlinedButton(
                  onPressed: () {
                    controller.settings.setNovelReaderLineSpacing(
                      controller.settings.novelReaderLineSpacing.value - 0.1,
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
          ListTile(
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
                          visible:
                              AppColor.novelThemes.keys.toList().indexOf(e) ==
                                  controller.settings.novelReaderTheme.value,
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
          Container(
            margin: AppStyle.edgeInsetsV12,
            padding: AppStyle.edgeInsetsA8,
            decoration: BoxDecoration(
              borderRadius: AppStyle.radius4,
              color: AppColor
                  .novelThemes[controller.settings.novelReaderTheme.value]!
                  .first,
            ),
            child: Text(
              """这是一段测试文字，可以预览上面的设置效果。

　　晋太元中，武陵人捕鱼为业。缘溪行，忘路之远近。忽逢桃花林，夹岸数百步，中无杂树，芳草鲜美，落英缤纷。渔人甚异之，复前行，欲穷其林。
　　林尽水源，便得一山，山有小口，仿佛若有光。便舍船，从口入。初极狭，才通人。复行数十步，豁然开朗。土地平旷，屋舍俨然，有良田、美池、桑竹之属。阡陌交通，鸡犬相闻。其中往来种作，男女衣着，悉如外人。黄发垂髫，并怡然自乐……"""
                  .i18n,
              //不需要跟随系统
              textScaler: const TextScaler.linear(1.0),
              style: TextStyle(
                fontFamily: controller.settings.novelReaderFontFamily,
                fontSize:
                    controller.settings.novelReaderFontSize.value.toDouble(),
                height: controller.settings.novelReaderLineSpacing.value,
                color: AppColor
                    .novelThemes[controller.settings.novelReaderTheme.value]!
                    .last,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildDownloadSettings() {
    return Obx(
      () => ListView(
        padding: AppStyle.edgeInsetsA12,
        children: [
          SwitchListTile(
            value: controller.settings.downloadAllowCellular.value,
            onChanged: (e) {
              controller.settings.setDownloadAllowCellular(e);
            },
            title: Text("允许使用流量下载".ui),
            subtitle: Text("关闭后只在 Wi-Fi 下下载，切到流量会自动暂停".ui),
          ),
          ListTile(
            title: Text("漫画最大任务数".ui),
            onTap: () {
              controller.setDownloadComicTask();
            },
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  controller.settings.downloadComicTaskCount.value == 0
                      ? "无限制".ui
                      : controller.settings.downloadComicTaskCount.toString(),
                ),
                AppStyle.hGap4,
                const Icon(
                  Icons.chevron_right,
                  color: Colors.grey,
                ),
              ],
            ),
          ),
          ListTile(
            title: Text("小说最大任务数".ui),
            onTap: () {
              controller.setDownloadNovelTask();
            },
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  controller.settings.downloadNovelTaskCount.value == 0
                      ? "无限制".ui
                      : controller.settings.downloadNovelTaskCount.toString(),
                ),
                AppStyle.hGap4,
                const Icon(
                  Icons.chevron_right,
                  color: Colors.grey,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildSelectedButton(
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

  /// 本地漫画索引：资料日期、笔数与手动更新
  Widget _buildComicIndexTile(ComicIndexService comicIndex) {
    final info = comicIndex.info.value;
    String subtitle;
    if (info == null) {
      subtitle = "读取中".ui;
    } else {
      final time = info.generatedTime;
      String two(int v) => v.toString().padLeft(2, '0');
      final date = time == null
          ? ""
          : "${time.year}-${two(time.month)}-${two(time.day)} ${two(time.hour)}:${two(time.minute)}";
      subtitle =
          "共 ${info.count} 部 · 资料时间 $date · ${info.downloaded ? "已从 GitHub 更新" : "App 内建"}"
              .ui;
    }
    return ListTile(
      title: Text("本地漫画索引".ui),
      subtitle: Text(subtitle),
      trailing: comicIndex.updating.value
          ? const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : OutlinedButton(
              onPressed: () => _updateComicIndex(comicIndex),
              child: Text("检查更新".ui),
            ),
    );
  }

  Future<void> _updateComicIndex(ComicIndexService comicIndex) async {
    final result = await comicIndex.refresh(force: true);
    switch (result) {
      case ComicIndexUpdateResult.updated:
        SmartDialog.showToast("已更新本地漫画索引".ui);
      case ComicIndexUpdateResult.upToDate:
        SmartDialog.showToast("本地漫画索引已是最新".ui);
      case ComicIndexUpdateResult.failed:
        SmartDialog.showToast("更新失败，请检查网络后再试".ui);
      case ComicIndexUpdateResult.skipped:
      case ComicIndexUpdateResult.busy:
        break;
    }
  }
}
