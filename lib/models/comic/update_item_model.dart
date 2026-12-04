import 'dart:convert';

import 'package:zai_x/models/json_utils.dart';

class ComicUpdateItemModel {
  ComicUpdateItemModel({
    required this.comicId,
    required this.title,
    this.islong,
    this.authors,
    this.types,
    this.cover,
    this.status,
    this.lastUpdateChapterName,
    this.lastUpdateChapterId,
    this.lastUpdatetime,
  });

  factory ComicUpdateItemModel.fromJson(Map<String, dynamic> json) =>
      ComicUpdateItemModel(
        comicId: asInt(json['comic_id']),
        title: asString(json['title']),
        islong: asNullableInt(json['islong']),
        authors: asNullableString(json['authors']),
        types: asNullableString(json['types']),
        cover: asNullableString(json['cover']),
        status: asNullableString(json['status']),
        lastUpdateChapterName:
            asNullableString(json['last_update_chapter_name']),
        lastUpdateChapterId: asNullableInt(json['last_update_chapter_id']),
        lastUpdatetime: asNullableInt(json['last_updatetime']),
      );

  int comicId;
  String title;
  int? islong;
  String? authors;
  String? types;
  String? cover;
  String? status;
  String? lastUpdateChapterName;
  int? lastUpdateChapterId;
  int? lastUpdatetime;

  @override
  String toString() => jsonEncode(this);

  Map<String, dynamic> toJson() => <String, dynamic>{
        'comic_id': comicId,
        'title': title,
        'islong': islong,
        'authors': authors,
        'types': types,
        'cover': cover,
        'status': status,
        'last_update_chapter_name': lastUpdateChapterName,
        'last_update_chapter_id': lastUpdateChapterId,
        'last_updatetime': lastUpdatetime,
      };
}
