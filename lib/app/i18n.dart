import 'dart:ui';

import 'package:zai_x/app/i18n_dict.g.dart';
import 'package:zai_x/app/i18n_translations.dart';

/// UI localization and Simplified/Traditional conversion for server content.
/// UI literals use [I18nString.ui]; server-provided text uses [I18nString.i18n].
/// Source literals are Simplified Chinese and Traditional output uses Taiwanese wording.
/// 整句对照表由 tools/i18n/gen_dict.py 生成（OpenCC s2twp 品质）；
/// 插值组合出的字串走逐字备援表。
extension I18nString on String {
  String get i18n => AppI18n.convert(this);
  String get ui => AppI18n.translate(this);
}

class AppI18n {
  AppI18n._();

  static const int followSystem = 0;
  static const int simplifiedChinese = 1;
  static const int traditionalChinese = 2;
  static const int english = 3;
  static const int vietnamese = 4;

  static int _mode = english;

  static bool get useTraditional =>
      locale.languageCode == 'zh' && locale.countryCode == 'TW';

  static set useTraditional(bool value) {
    _mode = value ? traditionalChinese : simplifiedChinese;
  }

  static Locale get locale {
    switch (_mode) {
      case simplifiedChinese:
        return const Locale('zh', 'CN');
      case traditionalChinese:
        return const Locale('zh', 'TW');
      case vietnamese:
        return const Locale('vi');
      case followSystem:
        return _supportedSystemLocale();
      case english:
      default:
        return const Locale('en');
    }
  }

  /// 语言设置
  /// * [0] 跟随系统
  /// * [1] 简体中文
  /// * [2] 繁体中文
  /// * [3] English
  /// * [4] Tiếng Việt
  static void apply(int mode) {
    _mode = mode >= followSystem && mode <= vietnamese ? mode : english;
  }

  static Locale _supportedSystemLocale() {
    try {
      final locale = PlatformDispatcher.instance.locale;
      const hantRegions = {'TW', 'HK', 'MO'};
      if (locale.languageCode == 'zh') {
        return locale.scriptCode == 'Hant' ||
                hantRegions.contains(locale.countryCode)
            ? const Locale('zh', 'TW')
            : const Locale('zh', 'CN');
      }
      if (locale.languageCode == 'vi') {
        return const Locale('vi');
      }
      if (locale.languageCode == 'en') return const Locale('en');
    } catch (_) {}
    return const Locale('en');
  }

  static String translate(String text) {
    if (text.isEmpty) return text;
    final selectedLocale = locale;
    if (selectedLocale.languageCode == 'en') {
      return kEnglishTranslations[text] ??
          translateDynamic(text, isVietnamese: false) ??
          text;
    }
    if (selectedLocale.languageCode == 'vi') {
      return kVietnameseTranslations[text] ??
          translateDynamic(text, isVietnamese: true) ??
          text;
    }
    return selectedLocale.countryCode == 'TW' ? convert(text) : text;
  }

  static String convert(String text) {
    if (!useTraditional || text.isEmpty) return text;
    // UI 字面量快路径（整句 s2twp 品质）
    final hit = kZhHantPhraseMap[text];
    if (hit != null) return hit;
    // 通用转换：OpenCC 全量词表最长词优先，适用于服务器内容与插值字串
    final sb = StringBuffer();
    final n = text.length;
    int i = 0;
    while (i < n) {
      final cu = text.codeUnitAt(i);
      // 非 CJK 直接复制（HTML 标签、数字、英文等）
      if (cu < 0x2E80) {
        sb.writeCharCode(cu);
        i++;
        continue;
      }
      var matched = false;
      var maxLen = n - i;
      if (maxLen > kZhHantMaxKeyLen) maxLen = kZhHantMaxKeyLen;
      for (var l = maxLen; l >= 1; l--) {
        final v = kZhHantConvMap[text.substring(i, i + l)];
        if (v != null) {
          sb.write(v);
          i += l;
          matched = true;
          break;
        }
      }
      if (!matched) {
        sb.writeCharCode(cu);
        i++;
      }
    }
    return sb.toString();
  }
}
