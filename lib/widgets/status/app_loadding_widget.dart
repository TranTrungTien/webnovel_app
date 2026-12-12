import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class AppLoaddingWidget extends StatelessWidget {
  static const double pageSize = 200;
  static const double compactSize = 128;

  final String? message;
  final Color? messageColor;
  final double _size;
  final EdgeInsets padding;

  const AppLoaddingWidget({
    super.key,
    this.message,
    this.messageColor,
  })  : _size = pageSize,
        padding = const EdgeInsets.all(12);

  const AppLoaddingWidget.compact({
    super.key,
    this.message,
    this.messageColor,
  })  : _size = compactSize,
        padding = EdgeInsets.zero;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: padding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LottieBuilder.asset(
              'assets/lotties/loadding.json',
              width: _size,
            ),
            if (message != null) ...[
              const SizedBox(height: 8),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: TextStyle(color: messageColor),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
