import 'package:flutter/material.dart';
import 'package:zai_x/app/app_style.dart';
import 'package:zai_x/app/utils.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';

import 'package:lottie/lottie.dart';
import 'package:zai_x/app/i18n.dart';

class AppErrorWidget extends StatelessWidget {
  final VoidCallback? onRefresh;
  final VoidCallback? onBack;
  final String errorMsg;
  final Error? error;
  const AppErrorWidget({
    this.errorMsg = "",
    this.onRefresh,
    this.onBack,
    this.error,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: AppStyle.edgeInsetsA12,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LottieBuilder.asset(
            'assets/lotties/error.json',
            width: 260,
            repeat: false,
          ),
          Text(
            onBack == null ? "$errorMsg\r\n点击刷新".ui : errorMsg,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
          if (onBack != null) ...[
            AppStyle.vGap12,
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              children: [
                OutlinedButton(
                  onPressed: onRefresh,
                  child: Text("重试".ui),
                ),
                TextButton(
                  onPressed: onBack,
                  child: Text("返回".ui),
                ),
              ],
            ),
          ],
          Visibility(
            visible: error != null,
            child: Padding(
              padding: AppStyle.edgeInsetsT12,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  textStyle: Get.textTheme.bodySmall,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: () {
                  Utils.copyText("$errorMsg\n${error?.stackTrace?.toString()}");
                  SmartDialog.showToast("已复制详细信息".ui);
                },
                child: Text("复制详细信息".ui),
              ),
            ),
          ),
        ],
      ),
    );

    return Center(
      child: onBack == null
          ? GestureDetector(
              onTap: onRefresh,
              child: content,
            )
          : content,
    );
  }
}
