import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:zai_x/app/app_error.dart';
import 'package:zai_x/requests/common/api.dart';
import 'package:zai_x/requests/common/custom_interceptor.dart';
import 'package:zai_x/services/user_service.dart';
import 'package:zai_x/app/i18n.dart';

class HttpClient {
  static HttpClient? _httpUtil;

  static HttpClient get instance {
    _httpUtil ??= HttpClient();
    return _httpUtil!;
  }

  late Dio dio;
  HttpClient() {
    dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 90),
        sendTimeout: const Duration(seconds: 20),
      ),
    );
    dio.interceptors.add(CustomInterceptor());
  }

  /// 检查接口返回码
  /// 登录失效(errno==99)时自动清除登录状态并弹出重新登录
  static void checkErrno(Map data) {
    var errno = int.tryParse(data['errno'].toString()) ?? 0;
    if (errno == 99) {
      unawaited(UserService.instance.onLoginRequired());
    }
    if (errno != 0) {
      throw AppError(data['errmsg'].toString(), code: errno);
    }
  }

  /// Maps non-2xx responses while preserving backend auth, rate-limit, and
  /// plain-text error details.
  static AppError errorFromBadResponse(
    int statusCode,
    dynamic rawData, {
    void Function()? onUnauthorized,
  }) {
    Map<String, dynamic>? jsonMap;
    String? plainText;

    if (rawData is Map) {
      jsonMap = Map<String, dynamic>.from(rawData);
    } else if (rawData is String) {
      final trimmed = rawData.trim();
      if (trimmed.startsWith('{') && trimmed.endsWith('}')) {
        try {
          final decoded = jsonDecode(trimmed);
          if (decoded is Map) jsonMap = Map<String, dynamic>.from(decoded);
        } catch (_) {
          plainText = trimmed;
        }
      } else if (trimmed.isNotEmpty) {
        plainText = trimmed;
      }
    }

    final errno = int.tryParse('${jsonMap?['errno'] ?? 0}') ?? 0;
    final errmsg = jsonMap?['errmsg']?.toString().trim() ?? '';

    if (statusCode == 401 || errno == 99) {
      onUnauthorized?.call();
      return AppError(
        errmsg.isNotEmpty ? errmsg : '登录已过期，请重新登录'.ui,
        code: errno == 99 ? 99 : 401,
      );
    }

    if (statusCode == 429) {
      final retryAfter =
          int.tryParse('${jsonMap?['retry_after_seconds'] ?? ''}');
      final message = retryAfter != null && retryAfter > 0
          ? 'Thao tác quá nhanh, vui lòng thử lại sau ${retryAfter}s'
          : 'Thao tác quá nhanh, vui lòng thử lại sau ít phút';
      return AppError(message, code: 429);
    }

    if (statusCode == 503 && plainText != null) {
      return AppError(plainText, code: 503);
    }

    if (errmsg.isNotEmpty) {
      return AppError(errmsg, code: errno != 0 ? errno : statusCode);
    }

    return AppError('请求失败：${statusCode > 0 ? statusCode : -1}'.ui,
        code: statusCode);
  }

  /// Get请求
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    String baseUrl = Api.BASE_URL,
    CancelToken? cancel,
    bool withDefaultParameter = true,
    bool needLogin = false,
    ResponseType responseType = ResponseType.json,
    bool checkCode = false,
    int timeoutRetries = 0,
  }) async {
    Map<String, dynamic> header = {};
    final params = <String, dynamic>{...?queryParameters};
    var query = Api.getDefaultParameter(withUid: needLogin);
    if (withDefaultParameter) {
      params.addAll(query);
    }
    if (needLogin) {
      if (UserService.instance.logined.value) {
        header['Authorization'] = 'Bearer ${UserService.instance.dmzjToken}';
      }
    }

    var retriesRemaining = timeoutRetries;
    while (true) {
      try {
        var result = await dio.get(
          baseUrl + path,
          queryParameters: params,
          options: Options(
            responseType: responseType,
            headers: header,
          ),
          cancelToken: cancel,
        );
        var body = result.data;
        if (checkCode) {
          if (body is String) {
            body = jsonDecode(body);
          }
          if (body is Map) {
            checkErrno(body);
            return body['data'];
          }
        }
        return body;
      } on DioException catch (e) {
        if (e.type == DioExceptionType.cancel) {
          rethrow;
        }
        if (retriesRemaining > 0 &&
            (e.type == DioExceptionType.connectionTimeout ||
                e.type == DioExceptionType.receiveTimeout ||
                e.error is TimeoutException)) {
          retriesRemaining--;
          await Future<void>.delayed(const Duration(milliseconds: 500));
          continue;
        }
        if (e.type == DioExceptionType.badResponse) {
          throw errorFromBadResponse(
            e.response?.statusCode ?? -1,
            e.response?.data,
            onUnauthorized: () =>
                unawaited(UserService.instance.onLoginRequired()),
          );
        }
        throw AppError("请求失败,请检查网络".ui);
      }
    }
  }

  /// Get 请求,返回JSON
  Future<dynamic> getJson(
    String path, {
    Map<String, dynamic>? queryParameters,
    String baseUrl = Api.BASE_URL,
    CancelToken? cancel,
    bool withDefaultParameter = true,
    bool needLogin = false,
    int timeoutRetries = 0,
    bool checkCode = false,
  }) async {
    var result = await get(
      path,
      queryParameters: queryParameters,
      baseUrl: baseUrl,
      cancel: cancel,
      withDefaultParameter: withDefaultParameter,
      needLogin: needLogin,
      responseType: ResponseType.json,
      checkCode: checkCode,
      timeoutRetries: timeoutRetries,
    );
    if (result is Map || result is List) {
      return result;
    } else if (result is String) {
      return jsonDecode(result);
    }
    return result;
  }

  /// Get 请求,返回Text
  Future<dynamic> getText(
    String path, {
    Map<String, dynamic>? queryParameters,
    String baseUrl = Api.BASE_URL,
    CancelToken? cancel,
    bool withDefaultParameter = true,
    bool needLogin = false,
    int timeoutRetries = 0,
  }) async {
    return await get(
      path,
      queryParameters: queryParameters,
      baseUrl: baseUrl,
      cancel: cancel,
      withDefaultParameter: withDefaultParameter,
      needLogin: needLogin,
      responseType: ResponseType.plain,
      timeoutRetries: timeoutRetries,
    );
  }

  /// Get 请求,返回解密后Bytes
  Future<Uint8List> getEncryptV4(
    String path, {
    Map<String, dynamic>? queryParameters,
    String baseUrl = Api.BASE_URL,
    CancelToken? cancel,
    bool withDefaultParameter = true,
    bool needLogin = false,
  }) async {
    var result = await get(
      path,
      queryParameters: queryParameters,
      baseUrl: baseUrl,
      cancel: cancel,
      withDefaultParameter: withDefaultParameter,
      needLogin: needLogin,
      responseType: ResponseType.plain,
    );
    var resultBytes = Api.decryptV4(result);
    return resultBytes;
  }

  /// Get 请求,返回byte
  Future<dynamic> getBytes(
    String path, {
    Map<String, dynamic>? queryParameters,
    String baseUrl = Api.BASE_URL,
    CancelToken? cancel,
    bool withDefaultParameter = true,
    bool needLogin = false,
  }) async {
    return await get(
      path,
      queryParameters: queryParameters,
      baseUrl: baseUrl,
      cancel: cancel,
      withDefaultParameter: withDefaultParameter,
      needLogin: needLogin,
      responseType: ResponseType.bytes,
    );
  }

  /// Post请求，返回Map
  Future<dynamic> postJson(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? data,
    String baseUrl = Api.BASE_URL,
    CancelToken? cancel,
    bool formUrlEncoded = false,
    bool checkCode = false,
    bool needLogin = false,
  }) async {
    Map<String, dynamic> header = {};
    final params = <String, dynamic>{...?queryParameters};
    if (needLogin) {
      if (UserService.instance.logined.value) {
        header['Authorization'] = 'Bearer ${UserService.instance.dmzjToken}';
      }
    }
    try {
      var result = await dio.post(
        baseUrl + path,
        queryParameters: params,
        data: data,
        options: Options(
          responseType: ResponseType.json,
          headers: header,
          contentType:
              formUrlEncoded ? Headers.formUrlEncodedContentType : null,
        ),
        cancelToken: cancel,
      );
      var jsonMap = result.data;
      if (checkCode) {
        if (jsonMap is String) {
          jsonMap = jsonDecode(jsonMap);
        }
        if (jsonMap is! Map) {
          throw AppError("请求失败,请检查网络".ui);
        }
        checkErrno(jsonMap);
        return jsonMap['data'];
      }
      return result.data;
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        rethrow;
      }
      if (e.type == DioExceptionType.badResponse) {
        throw errorFromBadResponse(
          e.response?.statusCode ?? -1,
          e.response?.data,
          onUnauthorized: () =>
              unawaited(UserService.instance.onLoginRequired()),
        );
      }
      throw AppError("请求失败,请检查网络".ui);
    }
  }
}
