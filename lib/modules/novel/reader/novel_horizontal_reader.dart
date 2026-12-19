import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:zai_x/app/log.dart';
import 'package:get/get.dart';
import 'package:zai_x/app/i18n.dart';
import 'package:zai_x/widgets/status/app_loadding_widget.dart';

class NovelHorizontalReader extends StatefulWidget {
  final String text;
  final int? chapterId;
  final EdgeInsets? padding;
  final TextStyle style;
  final PageController? controller;
  final bool reverse;
  final Function(int index, int max)? onPageChanged;
  const NovelHorizontalReader(
    this.text, {
    this.chapterId,
    required this.style,
    this.controller,
    this.padding,
    this.reverse = false,
    this.onPageChanged,
    super.key,
  });

  static List<List<String>> splitText(ComputeParameter parameter) =>
      _NovelHorizontalReaderState.splitText(parameter);

  @override
  State<NovelHorizontalReader> createState() => _NovelHorizontalReaderState();
}

class _NovelHorizontalReaderState extends State<NovelHorizontalReader> {
  List<List<String>> textPages = [];
  Size _viewportSize = Size.zero;
  TextStyle textStyle = const TextStyle();
  double maxWidth = 500;
  double splitWidth = 500;
  double maxHeight = 800;
  double horizontalTextInset = 0;
  String text = "";
  double fontHieght = 16.0;
  EdgeInsets padding = EdgeInsets.zero;

  int index = 0;
  int _layoutGeneration = 0;

  void _updateViewport(Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    if ((_viewportSize.width - size.width).abs() < 0.5 &&
        (_viewportSize.height - size.height).abs() < 0.5) {
      return;
    }
    _viewportSize = size;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) resetText();
    });
  }

  void resetText() {
    text = widget.text;
    textStyle = widget.style;

    padding = widget.padding ?? EdgeInsets.zero;
    final viewW = _viewportSize.width > 0 ? _viewportSize.width : Get.width;
    final viewH = _viewportSize.height > 0 ? _viewportSize.height : Get.height;
    // Keep long reading lines at a comfortable measure on desktop/tablet while
    // retaining nearly the full width on phones. The page itself still fills
    // the viewport so page turns and tap zones remain unchanged.
    final horizontalInset = viewW >= 900
        ? ((viewW - 760) / 2).clamp(padding.left, double.infinity)
        : padding.left;
    final rightInset = viewW >= 900
        ? ((viewW - 760) / 2).clamp(padding.right, double.infinity)
        : padding.right;
    maxWidth =
        (viewW - horizontalInset - rightInset).clamp(60.0, double.infinity);
    // The painter is laid out inside a centered, width-constrained box below,
    // so it must draw from that box's left edge rather than offsetting within
    // the full-screen page canvas.
    horizontalTextInset = 0;
    // The isolate's lightweight width estimator is intentionally approximate.
    // Vietnamese glyphs with the configured fallback fonts paint wider than
    // its Latin sample, so reserve extra width on the capped desktop column to
    // prevent painted lines from escaping the reading measure.
    splitWidth = viewW >= 900 ? maxWidth * 0.8 : maxWidth;
    maxHeight =
        (viewH - padding.top - padding.bottom).clamp(60.0, double.infinity);
    if (text.isEmpty) {
      setState(() {
        textPages = [];
      });
      return;
    }
    initText();
  }

  @override
  void didUpdateWidget(covariant NovelHorizontalReader oldWidget) {
    super.didUpdateWidget(oldWidget);
    final chapterChanged = widget.chapterId != oldWidget.chapterId;
    if ((widget.text != oldWidget.text) ||
        chapterChanged ||
        widget.style != oldWidget.style ||
        widget.padding != oldWidget.padding) {
      final isSameChapterAppend = !chapterChanged &&
          oldWidget.text.isNotEmpty &&
          widget.text.startsWith(oldWidget.text);
      if (chapterChanged ||
          (widget.text != oldWidget.text && !isSameChapterAppend)) {
        index = 0;
        setState(() {
          textPages = [];
        });
        if (chapterChanged && widget.controller?.hasClients == true) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && widget.controller?.hasClients == true) {
              widget.controller!.jumpToPage(0);
            }
          });
        }
      }
      resetText();
    }
  }

  /// 分割文本
  Future initText() async {
    final generation = ++_layoutGeneration;
    var startTime = DateTime.now().millisecondsSinceEpoch;
    var fontSize = (textStyle.fontSize ?? 16).toDouble();
    var lineHeight = textStyle.height ?? 1.5;
    // 计算出出各个类型的大小
    Size chineseCharSize = calcFontSize("中".i18n,
        fontSize: fontSize.toDouble(), lineHeight: lineHeight);
    fontHieght = chineseCharSize.height;
    Size englishCharSize = calcFontSize(
        "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ",
        fontSize: fontSize.toDouble(),
        lineHeight: lineHeight);
    Size symbolCharSize = calcFontSize(",",
        fontSize: fontSize.toDouble(), lineHeight: lineHeight);
    Size spaceCharSize = calcFontSize(" ",
        fontSize: fontSize.toDouble(), lineHeight: lineHeight);
    // 计算可渲染的最大行数
    int maxLine = (maxHeight / chineseCharSize.height).floor().clamp(1, 200);
    // 在新线程中进行分页

    var pages = await compute(
      splitText,
      ComputeParameter(
        content: text,
        fontSize: fontSize.toDouble(),
        width: splitWidth,
        maxLine: maxLine,
        lineHeight: lineHeight,
        chineseWidth: chineseCharSize.width,
        englishWidth: englishCharSize.width / 52 * 1.06,
        symbolWidth: symbolCharSize.width,
        spaceWidth: spaceCharSize.width,
      ),
    );
    if (!mounted || generation != _layoutGeneration) return;
    Log.d("耗时:${DateTime.now().millisecondsSinceEpoch - startTime}ms".ui);
    Log.d("页数:${pages.length}".ui);
    if (pages.isNotEmpty && index >= pages.length) {
      index = pages.length - 1;
    }
    widget.onPageChanged?.call(index, pages.length);
    setState(() {
      textPages = pages;
    });
  }

  /// 文本处理、分页
  /// 由于TextPainter.layout无法在isolate中使用，且计算极其耗时，所以手动写一个处理方法
  /// 处理一段12万字的文本，TextPainter.layout需要耗时16000ms左右；此方法则可以到1600ms，且能用isolate
  /// 该方法还不是很完善，符号换行等还未实现，速度也可以再优化
  static List<List<String>> splitText(
    ComputeParameter parameter,
  ) {
    var str = parameter.content;
    final chars = <CharInfo>[];
    final punctuationExp = RegExp(r"\p{P}", unicode: true);
    final cjkExp = RegExp(r"[\u3400-\u9fff\uf900-\ufaff]");
    bool isSpace(int rune) =>
        rune == 0x20 || rune == 0x09 || rune == 0x00a0 || rune == 0x3000;
    bool isCombining(int rune) =>
        (rune >= 0x0300 && rune <= 0x036f) ||
        (rune >= 0x1ab0 && rune <= 0x1aff) ||
        (rune >= 0x1dc0 && rune <= 0x1dff) ||
        (rune >= 0x20d0 && rune <= 0x20ff) ||
        (rune >= 0xfe20 && rune <= 0xfe2f);
    double runeWidth(int rune) => isCombining(rune)
        ? 0
        : cjkExp.hasMatch(String.fromCharCode(rune))
            ? parameter.chineseWidth
            : parameter.englishWidth;

    final wordBuffer = StringBuffer();
    var wordWidth = 0.0;
    void flushWord() {
      if (wordBuffer.isEmpty) return;
      final word = wordBuffer.toString();
      if (wordWidth <= parameter.width) {
        chars.add(CharInfo(text: word, width: wordWidth, type: CharType.word));
      } else {
        // Only unusually long unspaced words are split; combining marks stay attached.
        for (final rune in word.runes) {
          final char = String.fromCharCode(rune);
          if (isCombining(rune) &&
              chars.isNotEmpty &&
              chars.last.type == CharType.word) {
            final last = chars.removeLast();
            chars.add(CharInfo(
                text: last.text + char,
                width: last.width,
                type: CharType.word));
          } else {
            chars.add(CharInfo(
                text: char, width: runeWidth(rune), type: CharType.word));
          }
        }
      }
      wordBuffer.clear();
      wordWidth = 0;
    }

    for (final rune in str.runes) {
      final char = String.fromCharCode(rune);
      if (rune == 0x0d) continue;
      if (rune == 0x0a) {
        flushWord();
        chars.add(CharInfo(text: "", width: 0, type: CharType.newline));
      } else if (isSpace(rune)) {
        flushWord();
        chars.add(CharInfo(
          text: char,
          width: rune == 0x3000 ? parameter.chineseWidth : parameter.spaceWidth,
          type: CharType.symbol,
        ));
      } else if (cjkExp.hasMatch(char)) {
        flushWord();
        chars.add(CharInfo(
            text: char, width: parameter.chineseWidth, type: CharType.chinese));
      } else if (punctuationExp.hasMatch(char)) {
        if (wordBuffer.isNotEmpty && "，。！？；：,.!?;:)]}」』】”’'\"".contains(char)) {
          wordBuffer.write(char);
          wordWidth += parameter.symbolWidth;
        } else {
          flushWord();
          chars.add(CharInfo(
              text: char, width: parameter.symbolWidth, type: CharType.symbol));
        }
      } else {
        wordBuffer.write(char);
        wordWidth += runeWidth(rune);
      }
    }
    flushWord();

    //开始分页
    List<String> rows = [];
    List<List<String>> pages = [];
    String rowStr = "";
    double rowWidth = 0;
    for (var item in chars) {
      //是否超出了最大行数
      if (rows.length >= parameter.maxLine) {
        pages.add(rows);
        rows = [];
      }
      //新行
      if (item.type == CharType.newline) {
        rows.add(rowStr);
        rowStr = "";
        rowWidth = 0;
        //rowStr += item.text;
        continue;
      }
      //是否超出了最大宽度
      if ((rowWidth + item.width) > parameter.width && rowStr.isNotEmpty) {
        rows.add(rowStr);
        rowStr = "";
        rowWidth = 0;
      }
      if (rowStr.isEmpty &&
          item.type == CharType.symbol &&
          item.text != '\u3000' &&
          item.text.trim().isEmpty) {
        continue;
      }
      rowStr += item.text;
      rowWidth += item.width;
    }
    rows.add(rowStr);
    pages.add(rows);
    if (pages.length == 1 &&
        pages.first.length == 1 &&
        pages.first.first.isEmpty) {
      return [];
    }
    return pages;
  }

  /// 计算文字大小
  Size calcFontSize(
    String text, {
    required double fontSize,
    required double lineHeight,
  }) {
    TextPainter textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: fontSize,
          height: lineHeight,
          locale: PlatformDispatcher.instance.locale,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    );
    textPainter.layout(maxWidth: 200);
    return textPainter.size;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _updateViewport(Size(constraints.maxWidth, constraints.maxHeight));
        return textPages.isEmpty
            // The reader page owns the network-load state. An empty text means its
            // full-page loader is active; keeping a second loader here duplicates it.
            ? widget.text.isEmpty
                ? const SizedBox.shrink()
                : AppLoaddingWidget.compact(message: "正在排版章节...".ui)
            : PageView.builder(
                controller: widget.controller,
                reverse: widget.reverse,
                itemCount: textPages.length,
                onPageChanged: (e) {
                  index = e;
                  widget.onPageChanged?.call(e, textPages.length);
                },
                itemBuilder: (_, i) {
                  return Container(
                    padding: widget.padding ?? EdgeInsets.zero,
                    child: Center(
                      child: SizedBox(
                        width: maxWidth,
                        height: maxHeight,
                        child: CustomPaint(
                          painter: NovelTextPainter(
                            textPages[i],
                            style: widget.style,
                            fontHieght: fontHieght,
                            horizontalInset: horizontalTextInset,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
      },
    );
  }
}

class NovelTextPainter extends CustomPainter {
  final TextStyle style;
  final double fontHieght;
  final double horizontalInset;
  final List<String> text;
  NovelTextPainter(
    this.text, {
    required this.style,
    required this.fontHieght,
    required this.horizontalInset,
  });
  @override
  void paint(Canvas canvas, Size size) {
    var startTime = DateTime.now().millisecondsSinceEpoch;

    var i = 0;
    for (var item in text) {
      TextSpan textSpan = TextSpan(
        text: item,
        style: style,
      );

      final textPainter = TextPainter(
        text: textSpan,
        maxLines: 1,
        textAlign: TextAlign.start,
        textDirection: TextDirection.ltr,
      );
      textPainter.layout(maxWidth: size.width);

      final offset = Offset(horizontalInset, i * fontHieght);
      textPainter.paint(canvas, offset);

      i++;
    }
    Log.d("绘制单页耗时:${DateTime.now().millisecondsSinceEpoch - startTime}ms".ui);
  }

  @override
  bool shouldRepaint(covariant NovelTextPainter oldDelegate) {
    return oldDelegate.style != style ||
        oldDelegate.text != text ||
        oldDelegate.fontHieght != fontHieght ||
        oldDelegate.horizontalInset != horizontalInset;
  }
}

enum CharType {
  //中文及全角符号
  chinese,
  //单词
  word,
  //数字
  number,
  //符号
  symbol,
  //换行符
  newline
}

class CharInfo {
  CharType type;
  String text;
  double width;
  CharInfo({
    required this.text,
    required this.width,
    required this.type,
  });
  @override
  String toString() {
    return "($type,$width,$text)";
  }
}

class ComputeParameter {
  String content;
  double width;
  double fontSize;
  double lineHeight;
  int maxLine;
  double chineseWidth;
  double englishWidth;
  double symbolWidth;
  double spaceWidth;
  ComputeParameter({
    required this.content,
    required this.fontSize,
    required this.width,
    required this.maxLine,
    required this.lineHeight,
    required this.chineseWidth,
    required this.englishWidth,
    required this.symbolWidth,
    required this.spaceWidth,
  });
}
