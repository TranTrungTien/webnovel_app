import 'package:flutter/material.dart';
import 'package:zai_x/widgets/app_icon_button.dart';
import 'package:zai_x/app/i18n.dart';
import 'package:zai_x/app/utils.dart';
import 'package:zai_x/modules/common/webview/webview_controller.dart';
import 'package:zai_x/widgets/status/app_error_widget.dart';
import 'package:zai_x/widgets/status/app_loadding_widget.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher_string.dart';
import 'package:webview_flutter/webview_flutter.dart';

class WebViewPage extends StatelessWidget {
  final String url;
  final WebViewPageController controller;
  WebViewPage({required this.url, super.key})
      : controller = Get.put(
          WebViewPageController(url),
          tag: DateTime.now().millisecondsSinceEpoch.toString(),
        );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Obx(
          () => Text(
            controller.title.value == "加载中"
                ? "加载中".ui
                : controller.title.value.i18n,
          ),
        ),
      ),
      body: Stack(
        children: [
          Obx(
            () => Offstage(
              offstage: controller.pageLoadding.value,
              child: WebViewWidget(
                controller: controller.webViewController,
              ),
            ),
          ),
          Obx(
            () => Offstage(
              offstage: !controller.pageLoadding.value,
              child: const AppLoaddingWidget(),
            ),
          ),
          Obx(
            () => Offstage(
              offstage: !controller.pageError.value,
              child: AppErrorWidget(
                errorMsg: controller.errorMsg.value,
                onRefresh: () => controller.refreshWeb(),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomAppBar(
        child: SizedBox(
          height: 56,
          child: Row(
            children: [
              Expanded(
                child: AppIconButton(
                  onPressed: () {
                    controller.webViewController.goBack();
                  },
                  icon: const Icon(Icons.chevron_left),
                ),
              ),
              Expanded(
                child: AppIconButton(
                  onPressed: () {
                    controller.webViewController.reload();
                  },
                  icon: const Icon(Icons.refresh),
                ),
              ),
              Expanded(
                child: AppIconButton(
                  onPressed: () {
                    controller.webViewController.goForward();
                  },
                  icon: const Icon(Icons.chevron_right),
                ),
              ),
              Expanded(
                child: AppIconButton(
                  onPressed: () async {
                    final current =
                        await controller.webViewController.currentUrl();
                    if (current != null && current.isNotEmpty) {
                      Utils.share(current);
                    }
                  },
                  icon: const Icon(Icons.share, size: 20),
                ),
              ),
              Expanded(
                child: AppIconButton(
                  onPressed: () async {
                    var current =
                        await controller.webViewController.currentUrl();
                    if (current != null && current.isNotEmpty) {
                      launchUrlString(current,
                          mode: LaunchMode.externalApplication);
                    }
                  },
                  icon: const Icon(Icons.open_in_browser),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
