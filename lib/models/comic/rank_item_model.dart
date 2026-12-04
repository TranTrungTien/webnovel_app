import 'dart:convert';

import 'package:zai_x/models/json_utils.dart';

class ComicRankListItemModel {
  ComicRankListItemModel({
    required this.comicId,
    required this.title,
    this.authors,
    this.status,
    this.cover,
    this.types,
    this.lastUpdatetime,
    this.lastUpdateChapterName,
    this.comicPy,
    this.num,
    this.tagId,
  });

  factory ComicRankListItemModel.fromJson(Map<String, dynamic> json) =>
      ComicRankListItemModel(
        comicId: asInt(json['comic_id']),
        title: asString(json['title']),
        authors: asNullableString(json['authors']),
        status: asNullableString(json['status']),
        cover: asNullableString(json['cover']),
        types: asNullableString(json['types']),
        lastUpdatetime: asNullableInt(json['last_updatetime']),
        lastUpdateChapterName:
            asNullableString(json['last_update_chapter_name']),
        comicPy: asNullableString(json['comic_py']),
        num: asNullableInt(json['num']),
        tagId: asNullableInt(json['tag_id']),
      );

  int comicId;
  String title;
  String? authors;
  String? status;
  String? cover;
  String? types;
  int? lastUpdatetime;
  String? lastUpdateChapterName;
  String? comicPy;
  int? num;
  int? tagId;

  @override
  String toString() => jsonEncode(this);

  Map<String, dynamic> toJson() => <String, dynamic>{
        'comic_id': comicId,
        'title': title,
        'authors': authors,
        'status': status,
        'cover': cover,
        'types': types,
        'last_updatetime': lastUpdatetime,
        'last_update_chapter_name': lastUpdateChapterName,
        'comic_py': comicPy,
        'num': num,
        'tag_id': tagId,
      };
}
