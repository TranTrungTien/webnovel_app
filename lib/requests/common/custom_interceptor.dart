import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:zai_x/app/log.dart';

class CustomInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra["ts"] = DateTime.now().millisecondsSinceEpoch;
    super.onRequest(options, handler);
  }

  int _elapsedMs(RequestOptions options) {
    final ts = options.extra["ts"];
    return ts is int ? DateTime.now().millisecondsSinceEpoch - ts : -1;
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      final time = _elapsedMs(err.requestOptions);
      Log.e(
        '【HTTP请求错误】 耗时:${time}ms | ${err.requestOptions.method} '
        '${err.response?.statusCode ?? "-"} ${err.requestOptions.uri}',
        err.stackTrace,
      );
    }
    super.onError(err, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      final time = _elapsedMs(response.requestOptions);
      Log.i(
        '【HTTP请求响应】 耗时:${time}ms | ${response.requestOptions.method} '
        '${response.statusCode} ${response.requestOptions.uri}',
      );
    }
    super.onResponse(response, handler);
  }
}
