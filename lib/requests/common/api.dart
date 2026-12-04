// ignore_for_file: constant_identifier_names

import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:crypton/crypton.dart';
import 'package:zai_x/app/app_error.dart';
import 'package:zai_x/services/user_service.dart';
import 'package:zai_x/app/i18n.dart';

class Api {
  static const String DMZJ_DOMAIN_NAME = "dmzj.com";
  static const String IDMZJ_DOMAIN_NAME = "idmzj.com";
  static const String MUWAI_DOMAIN_NAME = "muwai.com";
  static const String DOMAIN_NAME = "zaimanhua.com";

  /// Configurable backend origin via `--dart-define=WEBNOVEL_SERVER_URL=https://...`
  static const String SERVER_ORIGIN = String.fromEnvironment(
    'WEBNOVEL_SERVER_URL',
    defaultValue: 'http://localhost:3000',
  );

  /// V3接口，无加密
  static const String BASE_URL = "$SERVER_ORIGIN/app/v1";

  /// 官方 App 较新的接口（专题等）
  static const String BASE_URL_API = "$SERVER_ORIGIN/app/v1";

  /// 用户
  static const String BASE_URL_USER = "$SERVER_ORIGIN/v1";

  /// 签到
  static const String BASE_SIGN_IN_USER = "$SERVER_ORIGIN/lpi/v1";

  /// Interface
  static const String BASE_URL_INTERFACE = "$SERVER_ORIGIN/app/v1";

  /// V4 API的密钥
  static const V4_PRIVATE_KEY =
      "MIICeAIBADANBgkqhkiG9w0BAQEFAASCAmIwggJeAgEAAoGBAK8nNR1lTnIfIes6oRWJNj3mB6OssDGx0uGMpgpbVCpf6+VwnuI2stmhZNoQcM417Iz7WqlPzbUmu9R4dEKmLGEEqOhOdVaeh9Xk2IPPjqIu5TbkLZRxkY3dJM1htbz57d/roesJLkZXqssfG5EJauNc+RcABTfLb4IiFjSMlTsnAgMBAAECgYEAiz/pi2hKOJKlvcTL4jpHJGjn8+lL3wZX+LeAHkXDoTjHa47g0knYYQteCbv+YwMeAGupBWiLy5RyyhXFoGNKbbnvftMYK56hH+iqxjtDLnjSDKWnhcB7089sNKaEM9Ilil6uxWMrMMBH9v2PLdYsqMBHqPutKu/SigeGPeiB7VECQQDizVlNv67go99QAIv2n/ga4e0wLizVuaNBXE88AdOnaZ0LOTeniVEqvPtgUk63zbjl0P/pzQzyjitwe6HoCAIpAkEAxbOtnCm1uKEp5HsNaXEJTwE7WQf7PrLD4+BpGtNKkgja6f6F4ld4QZ2TQ6qvsCizSGJrjOpNdjVGJ7bgYMcczwJBALvJWPLmDi7ToFfGTB0EsNHZVKE66kZ/8Stx+ezueke4S556XplqOflQBjbnj2PigwBN/0afT+QZUOBOjWzoDJkCQClzo+oDQMvGVs9GEajS/32mJ3hiWQZrWvEzgzYRqSf3XVcEe7PaXSd8z3y3lACeeACsShqQoc8wGlaHXIJOHTcCQQCZw5127ZGs8ZDTSrogrH73Kw/HvX55wGAeirKYcv28eauveCG7iyFR0PFB/P/EDZnyb+ifvyEFlucPUI0+Y87F";
  static Uint8List decryptV4(String text) {
    try {
      RSAKeypair rsaKeypair =
          RSAKeypair(RSAPrivateKey.fromString(V4_PRIVATE_KEY));
      var decrypted = rsaKeypair.privateKey.decryptData(base64.decode(text));
      return decrypted;
    } catch (e) {
      throw AppError('返回数据解密失败'.ui);
    }
  }

  /// 签名
  static String sign(String content, String mode) {
    var utf8Content = utf8.encode(mode + content);

    return md5.convert(utf8Content).toString();
  }

  static const String VERSION = "3.8.2";

  /// 官方 App 的版本号，漫画详情与章节请求以参数 _v 送出。
  static const String APP_VERSION = "2.3.8";

  static String get timeStamp =>
      (DateTime.now().millisecondsSinceEpoch / 1000).toStringAsFixed(0);

  /// 默认的参数
  static Map<String, dynamic> getDefaultParameter({bool withUid = false}) {
    var map = <String, dynamic>{"channel": "android", "timestamp": timeStamp};
    if (withUid && UserService.instance.logined.value) {
      map.addAll({"uid": UserService.instance.userId});
    }
    return map;
  }

  /// 小说正文链接
  static String getNovelContentUrl(
      {required int volumeId, required int chapterId}) {
    return "$BASE_URL/novel/download/chapter?volumeId=$volumeId&chapterId=$chapterId";
  }

  /// 小说实时翻译 SSE 流链接
  static String getNovelStreamUrl(
      {required int volumeId, required int chapterId}) {
    return "$BASE_URL/novel/stream/chapter?volumeId=$volumeId&chapterId=$chapterId";
  }

  /// 段落译文校对反馈链接
  static String getNovelParagraphFeedbackUrl() {
    return "$BASE_URL/novel/paragraph/feedback";
  }
}
