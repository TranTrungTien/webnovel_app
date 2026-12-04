import 'dart:convert';

import 'package:zai_x/models/json_utils.dart';

class ComicChapterDetailModel {
  ComicChapterDetailModel({
    required this.chapterId,
    required this.comicId,
    required this.title,
    required this.chapterOrder,
    required this.direction,
    required this.pageUrl,
    required this.picnum,
    required this.pageUrlHd,
    this.canRead,
  });

  factory ComicChapterDetailModel.fromJson(Map<String, dynamic> json) {
    final pageUrl = asJsonList(json['page_url'])
        .where((e) => e != null)
        .map((e) => e.toString())
        .toList();
    final pageUrlHd = asJsonList(json['page_url_hd'])
        .where((e) => e != null)
        .map((e) => e.toString())
        .toList();

    return ComicChapterDetailModel(
      chapterId: asInt(json['chapter_id']),
      comicId: asInt(json['comic_id']),
      title: asString(json['title']),
      chapterOrder: asInt(json['chapter_order']),
      direction: asInt(json['direction']),
      pageUrl: pageUrl,
      picnum: asInt(json['picnum']),
      pageUrlHd: pageUrlHd,
      canRead: asT<bool?>(json['canRead']),
    );
  }

  int chapterId;
  int comicId;
  String title;
  int chapterOrder;
  int direction;
  List<String> pageUrl;
  int picnum;
  List<String> pageUrlHd;
  bool? canRead;

  bool get isLocked => pageUrl.isEmpty && pageUrlHd.isEmpty;

  @override
  String toString() {
    return jsonEncode(this);
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'chapter_id': chapterId,
        'comic_id': comicId,
        'title': title,
        'chapter_order': chapterOrder,
        'direction': direction,
        'page_url': pageUrl,
        'picnum': picnum,
        'page_url_hd': pageUrlHd,
        'canRead': canRead,
      };
}
