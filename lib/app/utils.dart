import 'package:universal_io/io.dart';

import 'package:extended_image/extended_image.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zai_x/app/app_style.dart';
import 'package:zai_x/app/log.dart';
import 'package:zai_x/app/platform_info.dart';
import 'package:zai_x/requests/common_request.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:intl/intl.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
// ignore: depend_on_referenced_packages
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher_string.dart';
import 'package:zai_x/app/i18n.dart';
import 'package:zai_x/services/app_update_service.dart';

class Utils {
  static late PackageInfo packageInfo;
  static DateFormat dateFormat = DateFormat("yyyy-MM-dd");
  static DateFormat dateTimeFormat = DateFormat("MM-dd HH:mm");
  static DateFormat dateTimeFormatWithYear = DateFormat("yyyy-MM-dd HH:mm");

  /// iPad 的分享面板是 popover，必须指定锚点，否则 share_plus 会直接报错。
  /// 没有具体按钮可锚定时，就以屏幕中央为锚点。
  static Rect? sharePositionOrigin() {
    var context = Get.context;
    if (context == null) return null;
    var size = MediaQuery.maybeSizeOf(context);
    if (size == null || size.isEmpty) return null;
    return Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: 1,
      height: 1,
    );
  }

  /// 版本号解析
  static int parseVersion(String version) {
    var sp = version.split('.');
    var num = "";
    for (var item in sp) {
      num = num + item.padLeft(2, '0');
    }
    return int.parse(num);
  }

  /// 时间戳格式化-秒
  static String formatTimestamp(int ts) {
    if (ts == 0) {
      return "----";
    }
    return formatTimestampMS(ts * 1000);
  }

  static String formatTimestampToDate(int ts) {
    if (ts == 0) {
      return "----";
    }
    var dt = DateTime.fromMillisecondsSinceEpoch(ts * 1000);
    return dateFormat.format(dt);
  }

  /// 相对时间：刚刚 / N分钟前 / N小时前 / N天前，超过 30 天显示日期
  /// 书架的「上次更新」用这个，跟官方 App 的显示方式一致
  static String friendlyTimestamp(int ts) {
    if (ts <= 0) {
      return "";
    }
    var dt = DateTime.fromMillisecondsSinceEpoch(ts * 1000);
    var diff = DateTime.now().difference(dt);
    if (diff.isNegative || diff.inMinutes < 1) {
      return "刚刚".ui;
    }
    if (diff.inMinutes < 60) {
      return "${diff.inMinutes}分钟前".ui;
    }
    if (diff.inHours < 24) {
      return "${diff.inHours}小时前".ui;
    }
    if (diff.inDays < 30) {
      return "${diff.inDays}天前".ui;
    }
    return formatTimestampToDate(ts);
  }

  /// 时间戳格式化-毫秒
  static String formatTimestampMS(int ts) {
    final dt = DateTime.fromMillisecondsSinceEpoch(ts);
    final dtNow = DateTime.now();
    final today = DateTime(dtNow.year, dtNow.month, dtNow.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final targetDay = DateTime(dt.year, dt.month, dt.day);
    final hhmm =
        "${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}";

    if (targetDay == today) {
      return "今天$hhmm".ui;
    }
    if (targetDay == yesterday) {
      return "昨天$hhmm".ui;
    }
    if (dt.year == dtNow.year) {
      return dateTimeFormat.format(dt);
    }
    return dateTimeFormatWithYear.format(dt);
  }

  /// Extracts a filesystem-safe filename from a URL or local path (strips query strings & illegal chars).
  static String safeImageFileName(String urlOrPath) {
    final uri = Uri.tryParse(urlOrPath);
    String rawName;
    if (uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.pathSegments.isNotEmpty) {
      rawName = uri.pathSegments.last;
    } else {
      rawName = p.basename(urlOrPath);
    }
    final sanitized =
        rawName.replaceAll(RegExp(r'[\\/:*?"<>|\r\n\t]'), '_').trim();
    if (sanitized.isEmpty || sanitized == '.' || sanitized == '..') {
      return "image_${DateTime.now().millisecondsSinceEpoch}.jpg";
    }
    if (!sanitized.contains('.')) {
      return "$sanitized.jpg";
    }
    return sanitized;
  }

  /// 检查相册权限
  static Future<bool> checkPhotoPermission() async {
    try {
      var status = await Permission.photos.status;
      if (status == PermissionStatus.granted) {
        return true;
      }
      status = await Permission.photos.request();
      if (status.isGranted) {
        return true;
      } else {
        SmartDialog.showToast("请授予相册权限".ui);
        return false;
      }
    } catch (e) {
      return false;
    }
  }

  /// 保存图片
  static void saveImage(String url) async {
    // [WEB_UI_PLACEHOLDER] Browser preview does not write to device storage.
    if (kIsWeb) {
      SmartDialog.showToast("Web预览暂不支持保存图片".ui);
      return;
    }
    if (AppPlatformInfo.isIOS && !await Utils.checkPhotoPermission()) {
      return;
    }
    try {
      Uint8List? data;
      if (url.startsWith("http")) {
        var provider = ExtendedNetworkImageProvider(url, cache: true);
        data = await provider.getNetworkImageData();
      } else {
        data = await File(url).readAsBytes();
      }

      if (data == null) {
        SmartDialog.showToast("图片保存失败".ui);
        return;
      }
      final fileName = safeImageFileName(url);
      if (AppPlatformInfo.isMacOS ||
          AppPlatformInfo.isWindows ||
          AppPlatformInfo.isLinux) {
        saveImageDetktop(fileName, data);
      } else {
        var cacheDir = await getTemporaryDirectory();
        var file = File(p.join(cacheDir.path, fileName));
        await file.writeAsBytes(data);
        final result = await ImageGallerySaverPlus.saveFile(
          file.path,
          name: fileName,
          isReturnPathOfIOS: true,
        );
        Log.d(result.toString());
        SmartDialog.showToast("保存成功".ui);
      }
    } catch (e) {
      SmartDialog.showToast("保存失败".ui);
    }
  }

  /// 保存图片-桌面平台
  static void saveImageDetktop(String fileName, Uint8List list) async {
    // [WEB_UI_PLACEHOLDER] Native file selector is disabled in browsers.
    if (kIsWeb) return;
    final FileSaveLocation? location =
        await getSaveLocation(suggestedName: fileName);
    if (location == null) {
      return;
    }
    final XFile file = XFile.fromData(list, name: fileName);
    await file.saveTo(location.path);
  }

  /// 分享
  static void share(String url, {String content = ""}) {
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
      useSafeArea: true,
      backgroundColor: Get.theme.cardColor,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.copy),
            title: Text("复制链接".ui),
            onTap: () {
              Get.back();
              Utils.copyText(url);
            },
          ),
          Visibility(
            visible: content.isNotEmpty,
            child: ListTile(
              leading: const Icon(Icons.copy),
              title: Text("复制标题与链接".ui),
              onTap: () {
                Get.back();
                Utils.copyText("$content\n$url");
              },
            ),
          ),
          ListTile(
            leading: const Icon(Icons.public),
            title: Text("浏览器打开".ui),
            onTap: () {
              Get.back();
              launchUrlString(url, mode: LaunchMode.externalApplication);
            },
          ),
          ListTile(
            leading: const Icon(Icons.share),
            title: Text("系统分享".ui),
            onTap: () {
              Get.back();
              SharePlus.instance.share(
                ShareParams(
                  text: content.isEmpty ? url : "$content\n$url",
                  sharePositionOrigin: sharePositionOrigin(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  /// 检查更新
  static void checkUpdate({bool showMsg = false}) async {
    try {
      int currentVer = Utils.parseVersion(packageInfo.version);
      CommonRequest request = CommonRequest();
      var versionInfo = await request.checkUpdate();
      if (versionInfo.versionNum > currentVer) {
        Get.dialog(
          AlertDialog(
            title: Text(
              "发现新版本 ${versionInfo.version}".ui,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18),
            ),
            content: Text(
              versionInfo.versionDesc,
              style: const TextStyle(fontSize: 14, height: 1.4),
            ),
            actionsPadding: AppStyle.edgeInsetsH12,
            actions: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () {
                        Get.back();
                      },
                      child: Text("取消".ui),
                    ),
                  ),
                  AppStyle.hGap12,
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                      ),
                      onPressed: () {
                        Get.back();
                        AppUpdateService.download(versionInfo);
                      },
                      child: Text("更新".ui),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      } else {
        if (showMsg) {
          SmartDialog.showToast("当前已经是最新版本了".ui);
        }
      }
    } catch (e) {
      Log.logPrint(e);
      if (showMsg) {
        SmartDialog.showToast("检查更新失败".ui);
      }
    }
  }

  /// 复制文本
  static void copyText(String text) async {
    try {
      await Clipboard.setData(ClipboardData(text: text));
      SmartDialog.showToast("已复制到剪切板".ui);
    } catch (e) {
      SmartDialog.showToast(e.toString());
    }
  }
}
