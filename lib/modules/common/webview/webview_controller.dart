import 'package:flutter/material.dart';
import 'package:zai_x/app/app_color.dart';
import 'package:zai_x/app/controller/base_controller.dart';
import 'package:zai_x/app/log.dart';
import 'package:zai_x/services/user_service.dart';
import 'package:get/get.dart';

import 'package:webview_flutter/webview_flutter.dart';

class WebViewPageController extends BaseController {
  static const Set<String> _trustedCookieDomains = {
    'dmzj.com',
    'idmzj.com',
    'muwai.com',
    'zaimanhua.com',
  };

  final String url;
  WebViewPageController(this.url);
  final WebViewController webViewController = WebViewController();
  var title = "加载中".obs;

  @override
  void onInit() {
    initWebView();
    super.onInit();
  }

  bool _isTrustedCookieHost(String host) {
    final normalized = host.toLowerCase();
    return _trustedCookieDomains.any(
      (domain) => normalized == domain || normalized.endsWith('.$domain'),
    );
  }

  void initWebView() async {
    final uri = Uri.tryParse(url.trim());
    if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) {
      pageLoadding.value = false;
      pageError.value = true;
      errorMsg.value = 'Invalid URL';
      return;
    }

    webViewController.setJavaScriptMode(JavaScriptMode.unrestricted);
    webViewController.setBackgroundColor(
        Get.isDarkMode ? Colors.black : AppColor.backgroundColor);
    webViewController.setNavigationDelegate(
      NavigationDelegate(
        onPageStarted: (String url) {
          pageLoadding.value = true;
        },
        onPageFinished: (String url) async {
          pageLoadding.value = false;
          title.value = (await webViewController.getTitle()) ?? "";
        },
        onNavigationRequest: (NavigationRequest request) {
          var nextUri = Uri.tryParse(request.url);
          Log.d(request.url);
          if (nextUri != null &&
              (nextUri.scheme == "https" || nextUri.scheme == "http")) {
            return NavigationDecision.navigate;
          }
          return NavigationDecision.prevent;
        },
      ),
    );

    final cookie = UserService.instance.userProfile.value?.cookieVal ?? "";
    final headers = <String, String>{};
    if (cookie.isNotEmpty && _isTrustedCookieHost(uri.host)) {
      headers["Cookie"] = cookie;
    }
    webViewController.loadRequest(uri, headers: headers);
  }

  void refreshWeb() {
    webViewController.reload();
  }
}
