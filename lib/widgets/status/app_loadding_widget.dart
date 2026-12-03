import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class AppLoaddingWidget extends StatelessWidget {
  final String? message;
  final Color? messageColor;
  final double width;
  final EdgeInsets padding;

  const AppLoaddingWidget({
    super.key,
    this.message,
    this.messageColor,
    this.width = 200,
    this.padding = const EdgeInsets.all(12),
  });

  const AppLoaddingWidget.compact({
    super.key,
    this.message,
    this.messageColor,
    this.width = 28,
  }) : padding = EdgeInsets.zero;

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
              width: width,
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
