import 'package:extended_image/extended_image.dart';
import 'package:flutter/material.dart';
import 'package:zai_x/widgets/app_icon_button.dart';
import 'package:zai_x/app/dialog_utils.dart';
import 'package:zai_x/services/app_settings_service.dart';
import 'package:zai_x/services/local_storage_service.dart';
import 'package:zai_x/services/novel_font_service.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:zai_x/app/i18n.dart';
import 'package:zai_x/services/notification_service.dart';
import 'package:zai_x/services/subscribe_notify_scheduler.dart';
import 'package:zai_x/services/subscribe_notify_service.dart';
import 'package:zai_x/services/user_service.dart';

class SettingsController extends GetxController {
  final settings = AppSettingsService.instance;
  var imageCacheSize = "正在计算缓存...".obs;
  var novelCacheSize = "正在计算缓存...".obs;

  /// 订阅更新提醒开关
  void setSubscribeNotify(bool value) async {
    if (value && !UserService.instance.logined.value) {
      SmartDialog.showToast("请先登录".ui);
      return;
    }
    var ok = await SubscribeNotifyScheduler.setEnabled(value);
    if (!ok) {
      SmartDialog.showToast("未取得通知权限".ui);
    }
  }

  void setSubscribeNotifyHours(int value) {
    settings.setSubscribeNotifyHours(value);
    SubscribeNotifyScheduler.apply();
  }

  /// 签到结果通知
  void setSignInNotify(bool value) async {
    if (value && !await AppNotification.requestPermission()) {
      SmartDialog.showToast("未取得通知权限".ui);
      return;
    }
    settings.setSignInNotify(value);
  }

  /// 立即跑一次订阅更新检查（用来确认通知链路是否正常）
  void checkSubscribeUpdateNow() async {
    if (!UserService.instance.logined.value) {
      SmartDialog.showToast("请先登录".ui);
      return;
    }
    try {
      SmartDialog.showLoading(msg: "检查中...".ui);
      await SubscribeNotifyScheduler.apply();
      var list = await SubscribeNotifyService.checkAndNotify(force: true);
      SmartDialog.dismiss();
      SmartDialog.showToast(
        list.isEmpty ? "没有新的更新".ui : "发现 ${list.length} 部作品有更新".ui,
      );
    } catch (e) {
      SmartDialog.dismiss();
      SmartDialog.showToast("检查失败：$e".ui);
    }
  }

  @override
  void onInit() {
    super.onInit();
    getImageCachedSize();
    getNovelCachedSize();
  }

  void getImageCachedSize() async {
    try {
      imageCacheSize.value = "正在计算缓存...";
      var bytes = await getCachedSizeBytes();
      imageCacheSize.value = "${(bytes / 1024 / 1024).toStringAsFixed(1)}MB";
    } catch (e) {
      imageCacheSize.value = "缓存计算失败";
    }
  }

  void getNovelCachedSize() async {
    try {
      novelCacheSize.value = "正在计算缓存...";
      var bytes = await LocalStorageService.instance.getNovelCacheSize();
      novelCacheSize.value = "${(bytes / 1024 / 1024).toStringAsFixed(1)}MB";
    } catch (e) {
      novelCacheSize.value = "缓存计算失败";
    }
  }

  void cleanImageCache() async {
    var result = await clearDiskCachedImages();
    if (!result) {
      SmartDialog.showToast("清除失败".ui);
    }
    getImageCachedSize();
  }

  void cleanNovelCache() async {
    var result = await LocalStorageService.instance.cleanNovelCacheSize();
    if (!result) {
      SmartDialog.showToast("清除失败".ui);
    }
    getNovelCachedSize();
  }

  void setDownloadComicTask() {
    Get.dialog(
      SimpleDialog(
        title: Text("漫画最大任务数".ui),
        children: [
          RadioGroup<int>(
            groupValue: settings.downloadComicTaskCount.value,
            onChanged: (e) {
              Get.back();
              settings.setDownloadComicTaskCount(e ?? 0);
            },
            child: Column(
              children: [0, 1, 2, 3, 4, 5]
                  .map(
                    (e) => RadioListTile<int>(
                      title: Text(e == 0 ? "无限制".ui : "$e个".ui),
                      value: e,
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  void setDownloadNovelTask() {
    Get.dialog(
      SimpleDialog(
        title: Text("小说最大任务数".ui),
        children: [
          RadioGroup<int>(
            groupValue: settings.downloadNovelTaskCount.value,
            onChanged: (e) {
              Get.back();
              settings.setDownloadNovelTaskCount(e ?? 0);
            },
            child: Column(
              children: [0, 1, 2, 3, 4, 5]
                  .map(
                    (e) => RadioListTile<int>(
                      title: Text(e == 0 ? "无限制".ui : "$e个".ui),
                      value: e,
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> pickNovelReaderFont() async {
    try {
      final path = await NovelFontService.instance.pickAndInstallFont(
        existingFontPaths: settings.novelReaderFontPaths,
      );
      if (path != null) {
        await settings.addNovelReaderFontPath(path);
      }
    } catch (e) {
      SmartDialog.showToast(e.toString());
    }
  }

  void showNovelReaderFontDialog() {
    Get.dialog(
      Obx(
        () => SimpleDialog(
          title: Text("选择字体".ui),
          children: [
            RadioGroup<String>(
              groupValue: settings.novelReaderFontPath.value,
              onChanged: (value) async {
                Get.back();
                await settings.setNovelReaderFontPath(value ?? '');
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  RadioListTile<String>(
                    title: Text("系统默认".ui),
                    value: '',
                  ),
                  ...settings.novelReaderFontPaths.map(
                    (path) => RadioListTile<String>(
                      title: Text(NovelFontService.instance.getFontName(path)),
                      controlAffinity: ListTileControlAffinity.leading,
                      secondary: AppIconButton(
                        tooltip: "删除字体".ui,
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => deleteNovelReaderFont(path),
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
                await pickNovelReaderFont();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> deleteNovelReaderFont(String path) async {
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
      await settings.deleteNovelReaderFontPath(path);
      SmartDialog.showToast("删除成功".ui);
    } catch (e) {
      SmartDialog.showToast(e.toString());
    }
  }
}
