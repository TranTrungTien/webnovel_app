import 'package:zai_x/app/platform_info.dart';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';
import 'package:zai_x/widgets/app_icon_button.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:flutter/services.dart';
import 'package:zai_x/app/app_color.dart';
import 'package:zai_x/app/app_constant.dart';
import 'package:zai_x/app/app_style.dart';
import 'package:zai_x/app/dialog_utils.dart';
import 'package:zai_x/app/log.dart';
import 'package:zai_x/modules/novel/reader/novel_horizontal_reader.dart';

import 'package:zai_x/modules/novel/reader/novel_reader_controller.dart';
import 'package:zai_x/services/user_service.dart';
import 'package:zai_x/widgets/custom_header.dart';
import 'package:zai_x/widgets/local_image.dart';
import 'package:zai_x/widgets/net_image.dart';
import 'package:zai_x/widgets/status/app_error_widget.dart';
import 'package:zai_x/widgets/status/app_loadding_widget.dart';
import 'package:get/get.dart';
import 'package:remixicon/remixicon.dart';
import 'package:zai_x/app/i18n.dart';

class NovelReaderPage extends GetView<NovelReaderController> {
  const NovelReaderPage({super.key});

  Color get color =>
      AppColor.novelThemes[controller.settings.novelReaderTheme.value]!.last;

  Widget _readerBody(Widget child) {
    return AppPlatformInfo.isWindows ? ExcludeSemantics(child: child) : child;
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      // 翻页键在这里吃掉，避免继续传给预设滚动动作
      onKeyEvent: (node, e) {
        if (e is KeyUpEvent) {
          controller.keyDown(e.logicalKey);
          Log.d(e.toString());
        }
        return NovelReaderController.isTurnPageKey(e.logicalKey)
            ? KeyEventResult.handled
            : KeyEventResult.ignored;
      },
      focusNode: controller.focusNode,
      autofocus: true,
      child: Theme(
        data: AppStyle.darkTheme,
        child: Obx(
          () => Scaffold(
            resizeToAvoidBottomInset: false,
            backgroundColor: AppColor
                .novelThemes[controller.settings.novelReaderTheme.value]!.first,
            body: _readerBody(Stack(
              children: [
                Obx(
                  () => Offstage(
                    offstage: controller.content.value.isEmpty,
                    child: GestureDetector(
                      onTap: () {
                        controller.setShowControls();
                      },
                      child: controller.isPicture.value
                          ? buildPicture()
                          : (controller.direction.value ==
                                  ReaderDirection.kUpToDown
                              ? buildVertical()
                              : buildHorizontal()),
                    ),
                  ),
                ),
                if (controller.direction.value != ReaderDirection.kUpToDown)
                  Positioned.fill(
                    child: Row(
                      children: [
                        Expanded(
                          flex: 1,
                          child: GestureDetector(
                            behavior: HitTestBehavior.translucent,
                            onTap: () {
                              controller.leftHandMode
                                  ? controller.nextPage()
                                  : controller.forwardPage();
                            },
                            child: Container(
                              width: double.infinity,
                              height: double.infinity,
                              color: Colors.transparent,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 8,
                          child: Container(),
                        ),
                        Expanded(
                          flex: 1,
                          child: GestureDetector(
                            behavior: HitTestBehavior.translucent,
                            onTap: () {
                              controller.leftHandMode
                                  ? controller.forwardPage()
                                  : controller.nextPage();
                            },
                            child: Container(
                              width: double.infinity,
                              height: double.infinity,
                              color: Colors.transparent,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                Obx(
                  () => Visibility(
                    visible: controller.pageLoadding.value,
                    child: AppLoaddingWidget(
                      messageColor: color,
                      message: controller.loadingChapterList.value
                          ? "正在加载章节目录...".ui
                          : "正在加载章节内容，首次翻译可能需要 20–40 秒...".ui,
                    ),
                  ),
                ),
                Obx(
                  () => Offstage(
                    offstage: !controller.pageError.value,
                    child: AppErrorWidget(
                      errorMsg: controller.errorMsg.value,
                      onRefresh: () => controller.loadContent(),
                      onBack: () => Get.back(),
                    ),
                  ),
                ),
                buildBottomStatus(),
                // Keep page-turn affordances visible when the toolbar is hidden.
                // The chapter navigation buttons live in the toolbar below.
                buildPageTurnAffordance(),
                //顶部
                Obx(
                  () => AnimatedPositioned(
                    top: controller.showControls.value
                        ? 0
                        : -(48 + AppStyle.statusBarHeight),
                    left: 0,
                    right: 0,
                    duration: controller.settings.eInkMode.value
                        ? Duration.zero
                        : const Duration(milliseconds: 100),
                    child: Container(
                      color: AppStyle.darkTheme.cardColor,
                      height: 48 + AppStyle.statusBarHeight,
                      padding: EdgeInsets.only(top: AppStyle.statusBarHeight),
                      child: Row(
                        children: [
                          AppIconButton(
                            onPressed: Get.back,
                            icon: const Icon(Icons.arrow_back),
                          ),
                          AppStyle.hGap12,
                          Expanded(
                            child: Text(
                              controller.chapterTitle.value.isNotEmpty
                                  ? controller.chapterTitle.value
                                  : controller
                                      .chapters[controller.chapterIndex.value]
                                      .chapterName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                //底部
                Obx(
                  () => AnimatedPositioned(
                    bottom: controller.showControls.value
                        ? 0
                        : -(104 + AppStyle.bottomBarHeight),
                    left: 0,
                    right: 0,
                    duration: controller.settings.eInkMode.value
                        ? Duration.zero
                        : const Duration(milliseconds: 100),
                    child: Container(
                      color: AppStyle.darkTheme.cardColor,
                      height: 104 + AppStyle.bottomBarHeight,
                      padding:
                          EdgeInsets.only(bottom: AppStyle.bottomBarHeight),
                      alignment: Alignment.center,
                      child: Container(
                        constraints: const BoxConstraints(
                          maxWidth: 500,
                        ),
                        child: Column(
                          children: [
                            buildSilderBar(),
                            Material(
                              color: AppStyle.darkTheme.cardColor,
                              child: Row(
                                children: [
                                  Expanded(
                                    child: AppIconButton(
                                      onPressed: controller.forwardChapter,
                                      icon: const Icon(Remix.skip_back_line),
                                      tooltip: "Chapter trước",
                                    ),
                                  ),
                                  Expanded(
                                    child: AppIconButton(
                                      onPressed: controller.showMenu,
                                      icon: const Icon(Remix.file_list_line),
                                    ),
                                  ),
                                  if (controller.direction.value !=
                                      ReaderDirection.kUpToDown)
                                    Expanded(
                                      child: AppIconButton(
                                        onPressed: _showParagraphPickerSheet,
                                        icon: const Icon(Remix.edit_2_line),
                                        tooltip: "Hiệu đính bản dịch",
                                      ),
                                    ),
                                  Expanded(
                                    child: AppIconButton(
                                      onPressed: controller.showSettings,
                                      icon: const Icon(Remix.settings_line),
                                    ),
                                  ),
                                  Expanded(
                                    child: AppIconButton(
                                      onPressed: controller.nextChapter,
                                      icon: const Icon(Remix.skip_forward_line),
                                      tooltip: "Chapter tiếp theo",
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            )),
          ),
        ),
      ),
    );
  }

  Widget buildPageTurnAffordance() {
    return Obx(
      () => Positioned.fill(
        child: IgnorePointer(
          child: AnimatedOpacity(
            opacity: !controller.showControls.value &&
                    !controller.pageLoadding.value &&
                    !controller.pageError.value &&
                    !controller.isPicture.value &&
                    controller.direction.value != ReaderDirection.kUpToDown &&
                    controller.maxPage.value > 1
                ? 1.0
                : 0.0,
            duration: const Duration(milliseconds: 180),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _pageTurnChevron(Icons.chevron_left_rounded),
                  _pageTurnChevron(Icons.chevron_right_rounded),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _pageTurnChevron(IconData icon) {
    return Container(
      width: 56,
      height: 56,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: AppStyle.radiusFull,
      ),
      child: Icon(icon, size: 28, color: color.withValues(alpha: 0.42)),
    );
  }

  Widget buildHorizontal() {
    return EasyRefresh(
      header: MaterialHeader2(
        triggerOffset: 80,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: AppStyle.radius24,
          ),
          padding: AppStyle.edgeInsetsA12,
          child: const Icon(
            Icons.arrow_circle_left,
            color: Colors.blue,
          ),
        ),
      ),
      footer: MaterialFooter2(
        triggerOffset: 80,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: AppStyle.radius24,
          ),
          padding: AppStyle.edgeInsetsA12,
          child: const Icon(
            Icons.arrow_circle_right,
            color: Colors.blue,
          ),
        ),
      ),
      refreshOnStart: false,
      onRefresh: () async {
        controller.forwardChapter();
      },
      onLoad: () async {
        controller.nextChapter();
      },
      child: NovelHorizontalReader(
        controller.content.value,
        chapterId: controller.chapter.chapterId,
        controller: controller.pageController,
        reverse: controller.direction.value == ReaderDirection.kRightToLeft,
        style: TextStyle(
          fontFamily: controller.settings.novelReaderFontFamily,
          fontWeight: FontWeight.w500,
          fontSize: controller.settings.novelReaderFontSize.value.toDouble(),
          height: controller.settings.novelReaderLineSpacing.value,
          color: AppColor
              .novelThemes[controller.settings.novelReaderTheme.value]!.last,
        ),
        padding: AppStyle.edgeInsetsA12.copyWith(
          left: 16,
          right: 16,
          top: AppStyle.statusBarHeight + 12,
          bottom: (controller.settings.novelReaderShowStatus.value ? 24 : 12),
        ),
        onPageChanged: (i, m) {
          controller.currentIndex.value = i;
          controller.maxPage.value = m;
        },
      ),
    );
  }

  Widget buildVertical() {
    return SizedBox(
      height: double.infinity,
      child: Padding(
        padding: EdgeInsets.only(
          top: AppStyle.statusBarHeight,
        ),
        child: Padding(
          padding: AppStyle.edgeInsetsA12.copyWith(
            left: 16,
            right: 16,
            bottom: (controller.settings.novelReaderShowStatus.value ? 32 : 12),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final columnWidth =
                  constraints.maxWidth >= 900 ? 760.0 : constraints.maxWidth;
              return Center(
                child: SizedBox(
                  width: columnWidth,
                  child: EasyRefresh(
                    header: MaterialHeader2(
                      triggerOffset: 80,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: AppStyle.radius24,
                        ),
                        padding: AppStyle.edgeInsetsA12,
                        child: const Icon(
                          Icons.arrow_circle_up,
                          color: Colors.blue,
                        ),
                      ),
                    ),
                    footer: MaterialFooter2(
                      triggerOffset: 80,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: AppStyle.radius24,
                        ),
                        padding: AppStyle.edgeInsetsA12,
                        child: const Icon(
                          Icons.arrow_circle_down,
                          color: Colors.blue,
                        ),
                      ),
                    ),
                    refreshOnStart: false,
                    onRefresh: () async {
                      controller.forwardChapter();
                    },
                    onLoad: () async {
                      controller.nextChapter();
                    },
                    child: SingleChildScrollView(
                      controller: controller.scrollController,
                      child: Obx(() {
                        final textColor = AppColor
                            .novelThemes[
                                controller.settings.novelReaderTheme.value]!
                            .last;
                        final textStyle = TextStyle(
                          fontFamily: controller.settings.novelReaderFontFamily,
                          fontWeight: FontWeight.w500,
                          fontSize: controller
                              .settings.novelReaderFontSize.value
                              .toDouble(),
                          height:
                              controller.settings.novelReaderLineSpacing.value,
                          color: textColor,
                        );
                        final paragraphSpacing =
                            (textStyle.fontSize! * 0.85).clamp(12.0, 28.0);
                        if (controller.paragraphs.isEmpty) {
                          return Text(
                            controller.content.value,
                            textAlign: TextAlign.start,
                            style: textStyle,
                          );
                        }
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final para in controller.paragraphs)
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onLongPress: () =>
                                    _showParagraphFeedbackSheet(para),
                                child: Padding(
                                  padding:
                                      EdgeInsets.only(bottom: paragraphSpacing),
                                  child: Text(
                                    para.isHumanLocked
                                        ? "　　${para.textVi} ✓"
                                        : "　　${para.textVi}",
                                    textAlign: TextAlign.start,
                                    style: textStyle,
                                  ),
                                ),
                              ),
                            if (controller.isStreaming.value)
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: textColor.withValues(alpha: 0.7),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      "AI đang dịch tiếp...",
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: textColor.withValues(alpha: 0.7),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        );
                      }),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget buildPicture() {
    return Padding(
      padding: EdgeInsets.only(
        top: AppStyle.statusBarHeight,
      ),
      child: EasyRefresh(
        header: MaterialHeader2(
          triggerOffset: 80,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: AppStyle.radius24,
            ),
            padding: AppStyle.edgeInsetsA12,
            child: Icon(
              controller.direction.value != ReaderDirection.kUpToDown
                  ? Icons.arrow_circle_left
                  : Icons.arrow_circle_up,
              color: Colors.blue,
            ),
          ),
        ),
        footer: MaterialFooter2(
          triggerOffset: 80,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: AppStyle.radius24,
            ),
            padding: AppStyle.edgeInsetsA12,
            child: Icon(
              controller.direction.value != ReaderDirection.kUpToDown
                  ? Icons.arrow_circle_right
                  : Icons.arrow_circle_down,
              color: Colors.blue,
            ),
          ),
        ),
        refreshOnStart: false,
        onRefresh: () async {
          controller.forwardChapter();
        },
        onLoad: () async {
          controller.nextChapter();
        },
        child: controller.direction.value != ReaderDirection.kUpToDown
            ? PageView.builder(
                controller: controller.pageController,
                itemCount: controller.pictures.length,
                reverse:
                    controller.direction.value == ReaderDirection.kRightToLeft,
                onPageChanged: (e) {
                  controller.currentIndex.value = e;
                  controller.maxPage.value = controller.pictures.length;
                },
                itemBuilder: (_, i) {
                  return Padding(
                    padding: EdgeInsets.only(
                      bottom: (controller.settings.novelReaderShowStatus.value
                          ? 24
                          : 12),
                    ),
                    child: GestureDetector(
                      onDoubleTap: () {
                        DialogUtils.showImageViewer(
                            i, controller.pictures.toList());
                      },
                      child: controller.isLocal
                          ? LocalImage(
                              controller.pictures[i],
                              fit: BoxFit.contain,
                            )
                          : NetImage(
                              controller.pictures[i],
                              fit: BoxFit.contain,
                              progress: true,
                            ),
                    ),
                  );
                })
            : ListView.separated(
                controller: controller.scrollController,
                itemCount: controller.pictures.length,
                padding: EdgeInsets.zero,
                separatorBuilder: (_, i) => AppStyle.vGap4,
                itemBuilder: (_, i) {
                  return GestureDetector(
                    onDoubleTap: () {
                      DialogUtils.showImageViewer(
                          i, controller.pictures.toList());
                    },
                    child: controller.isLocal
                        ? LocalImage(
                            controller.pictures[i],
                            fit: BoxFit.fitWidth,
                          )
                        : NetImage(
                            controller.pictures[i],
                            fit: BoxFit.fitWidth,
                            progress: true,
                          ),
                  );
                }),
      ),
    );
  }

  Widget buildSilderBar() {
    if (controller.direction.value == ReaderDirection.kUpToDown) {
      return Obx(
        () {
          var value = controller.progress.value.clamp(0.0, 1.0);
          var max = 1.0;
          return SizedBox(
            height: 48,
            child: Row(
              children: [
                Expanded(
                  child: Slider(
                    value: value,
                    max: max,
                    onChanged: (e) {
                      controller.scrollController.jumpTo(
                        controller.scrollController.position.maxScrollExtent *
                            e,
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      );
    }
    return Obx(
      () {
        var value = controller.currentIndex.value + 1.0;
        var max = controller.maxPage.value;
        if (value > max) {
          return const SizedBox(
            height: 48,
          );
        }
        return SizedBox(
          height: 48,
          child: Row(
            children: [
              Expanded(
                child: Slider(
                  value: value,
                  max: max.toDouble(),
                  onChanged: (e) {
                    controller.jumpToPage((e - 1).toInt());
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget buildBottomStatus() {
    return Positioned(
      right: 8,
      left: 8,
      bottom: 4,
      child: Obx(
        () => Offstage(
          offstage: !controller.settings.novelReaderShowStatus.value,
          child: Container(
            padding: AppStyle.edgeInsetsA12.copyWith(top: 4, bottom: 4),
            child: Obx(
              () => Row(
                children: [
                  buildConnectivity(),
                  buildBattery(),
                  const Expanded(child: SizedBox()),
                  controller.direction.value != ReaderDirection.kUpToDown
                      ? Text(
                          "Trang ${controller.currentIndex.value + 1} / ${controller.maxPage.value}",
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.0,
                            color: color.withValues(alpha: .72),
                          ),
                        )
                      : Text(
                          "${(controller.progress.value * 100).toStringAsFixed(0)}%",
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.0,
                            color: color.withValues(alpha: .72),
                          ),
                        ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildConnectivity() {
    var connectivityType = controller.connectivityType.value;
    IconData icon = Remix.wifi_line;
    var name = "WiFi";
    switch (connectivityType) {
      case ConnectivityResult.bluetooth:
        icon = Remix.wifi_line;
        name = "蓝牙".ui;
        break;
      case ConnectivityResult.ethernet:
        icon = Remix.computer_line;
        name = "有线".ui;
        break;
      case ConnectivityResult.mobile:
        icon = Remix.base_station_line;
        name = "流量".ui;
        break;
      case ConnectivityResult.wifi:
        icon = Remix.wifi_line;
        name = "WiFi";
        break;
      case ConnectivityResult.vpn:
        icon = Remix.shield_keyhole_line;
        name = "VPN";
        break;
      case ConnectivityResult.none:
        icon = Remix.wifi_off_line;
        name = "无网络".ui;
        break;
      case ConnectivityResult.other:
        icon = Remix.question_line;
        name = "未知".ui;
        break;
      default:
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(icon, size: 14, color: color.withValues(alpha: .72)),
        AppStyle.hGap4,
        Text(
          name,
          style: TextStyle(
              fontSize: 13, height: 1.0, color: color.withValues(alpha: .72)),
        ),
        AppStyle.hGap8,
      ],
    );
  }

  Widget buildBattery() {
    var battery = controller.batteryLevel.value;
    // IconData icon = Icons.battery_0_bar;
    // if (battery >= 90) {
    //   icon = Icons.battery_full_rounded;
    // } else if (battery < 90 && battery >= 80) {
    //   icon = Icons.battery_6_bar;
    // } else if (battery < 80 && battery >= 70) {
    //   icon = Icons.battery_5_bar;
    // } else if (battery < 70 && battery >= 50) {
    //   icon = Icons.battery_4_bar;
    // } else if (battery < 50 && battery >= 30) {
    //   icon = Icons.battery_3_bar;
    // } else if (battery < 30 && battery >= 20) {
    //   icon = Icons.battery_2_bar;
    // } else if (battery < 20 && battery >= 10) {
    //   icon = Icons.battery_1_bar;
    // } else {
    //   icon = Icons.battery_0_bar;
    // }
    return Visibility(
      visible: controller.showBattery.value,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          //Icon(icon, size: 12, color: color.withValues(alpha: .6)),
          Text(
            "电量 $battery%".ui,
            style: TextStyle(
                fontSize: 13, height: 1.0, color: color.withValues(alpha: .72)),
          ),
          AppStyle.hGap8,
        ],
      ),
    );
  }

  void _showParagraphPickerSheet() {
    if (controller.paragraphs.isEmpty) {
      SmartDialog.showToast("Chưa có đoạn văn để hiệu đính");
      return;
    }
    controller.setShowControls();
    Get.bottomSheet(
      SafeArea(
        child: Container(
          height: Get.height * 0.65,
          decoration: BoxDecoration(
            color: AppStyle.darkTheme.scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Theme(
            data: AppStyle.darkTheme,
            child: Column(
              children: [
                ListTile(
                  title: Text(
                    "Chọn đoạn để hiệu đính (${controller.paragraphs.length})",
                  ),
                  trailing: AppIconButton(
                    onPressed: () => Get.back(),
                    icon: const Icon(Icons.close),
                  ),
                  contentPadding: AppStyle.edgeInsetsL12,
                ),
                Divider(height: 1, color: Colors.grey.withValues(alpha: .2)),
                Expanded(
                  child: ListView.separated(
                    itemCount: controller.paragraphs.length,
                    separatorBuilder: (_, __) => Divider(
                      height: 1,
                      color: Colors.grey.withValues(alpha: .15),
                    ),
                    itemBuilder: (_, idx) {
                      final para = controller.paragraphs[idx];
                      return ListTile(
                        leading: Text(
                          "#${para.seqIndex}",
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                        title: Text(
                          para.textVi,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: para.isHumanLocked
                            ? const Icon(
                                Icons.lock_outline,
                                size: 16,
                                color: Colors.blueAccent,
                              )
                            : null,
                        onTap: () {
                          Get.back();
                          _showParagraphFeedbackSheet(para);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  Future<void> _showParagraphFeedbackSheet(NovelParagraphItem para) async {
    if (!UserService.instance.logined.value) {
      final loggedIn = await UserService.instance.login();
      if (!loggedIn) return;
    }
    final textController = TextEditingController(text: para.textVi);
    String selectedIssue = 'WRONG_PRONOUN';
    bool submitting = false;

    const issues = <MapEntry<String, String>>[
      MapEntry('WRONG_PRONOUN', 'Sai xưng hô'),
      MapEntry('UNNATURAL', 'Dịch cứng'),
      MapEntry('WRONG_TERM', 'Sai thuật ngữ'),
      MapEntry('GOOD_EXAMPLE', 'Dịch hay'),
    ];

    Get.bottomSheet(
      StatefulBuilder(
        builder: (context, setModalState) {
          return SafeArea(
            child: Container(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: MediaQuery.of(context).viewInsets.bottom + 16,
              ),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            "Hiệu đính đoạn #${para.seqIndex}",
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        if (para.isHumanLocked)
                          const Chip(
                            label:
                                Text("Đã khóa", style: TextStyle(fontSize: 11)),
                            visualDensity: VisualDensity.compact,
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: issues.map((entry) {
                        final selected = selectedIssue == entry.key;
                        return ChoiceChip(
                          label: Text(entry.value),
                          selected: selected,
                          onSelected: (_) {
                            setModalState(() => selectedIssue = entry.key);
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: textController,
                      maxLines: 5,
                      minLines: 2,
                      decoration: const InputDecoration(
                        labelText: "Bản dịch chuẩn (tùy chọn sửa trực tiếp)",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: submitting
                            ? null
                            : () async {
                                setModalState(() => submitting = true);
                                try {
                                  final edited = textController.text.trim();
                                  final isChanged = edited.isNotEmpty &&
                                      edited != para.textVi;
                                  await controller.submitParagraphFeedback(
                                    seqIndex: para.seqIndex,
                                    rating:
                                        selectedIssue == 'GOOD_EXAMPLE' ? 5 : 2,
                                    issueType: selectedIssue,
                                    correctedVi: isChanged ? edited : null,
                                  );
                                  Get.back();
                                  SmartDialog.showToast(
                                    isChanged
                                        ? "Đã khóa bản sửa & dạy lại AI"
                                        : "Đã gửi phản hồi cho AI",
                                  );
                                } catch (e) {
                                  setModalState(() => submitting = false);
                                  SmartDialog.showToast(
                                      "Gửi phản hồi thất bại: $e");
                                }
                              },
                        child: Text(
                            submitting ? "Đang gửi..." : "Lưu & dạy lại AI"),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      isScrollControlled: true,
    ).whenComplete(() => textController.dispose());
  }
}
