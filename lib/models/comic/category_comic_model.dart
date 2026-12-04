import 'dart:convert';

import 'package:zai_x/models/json_utils.dart';

class ComicCategoryComicModel {
  ComicCategoryComicModel({
    required this.id,
    required this.name,
    this.authors,
    this.types,
    this.status,
    this.lastUpdateChapterName,
    this.lastUpdateChapterId,
    this.lastUpdatetime,
    this.cover,
    this.comicPy,
    this.isFee,
    this.hotNum,
    this.authorTag,
    this.authorTagList,
    this.copyright,
  });

  factory ComicCategoryComicModel.fromJson(Map<String, dynamic> json) {
    final List<AuthorTag>? authorTagList = json['authorTagList'] is List
        ? asJsonList(json['authorTagList'])
            .whereType<Map>()
            .map((item) => AuthorTag.fromJson(asJsonMap(item)))
            .toList()
        : null;

    return ComicCategoryComicModel(
      id: asInt(json['id']),
      name: asString(json['name']),
      authors: asNullableString(json['authors']),
      types: asNullableString(json['types']),
      status: asNullableString(json['status']),
      lastUpdateChapterName: asNullableString(json['last_update_chapter_name']),
      lastUpdateChapterId: asNullableInt(json['last_update_chapter_id']),
      lastUpdatetime: asNullableInt(json['last_updatetime']),
      cover: asNullableString(json['cover']),
      comicPy: asNullableString(json['comic_py']),
      isFee: asT<bool?>(json['isFee']),
      hotNum: asNullableInt(json['hotNum']),
      authorTag: json['authorTag'] is Map
          ? AuthorTag.fromJson(asJsonMap(json['authorTag']))
          : null,
      authorTagList: authorTagList,
      copyright: asNullableInt(json['copyright']),
    );
  }

  int id;
  String name;
  String? authors;
  String? types;
  String? status;
  String? lastUpdateChapterName;
  int? lastUpdateChapterId;
  int? lastUpdatetime;
  String? cover;
  String? comicPy;
  bool? isFee;
  int? hotNum;
  AuthorTag? authorTag;
  List<AuthorTag>? authorTagList;
  int? copyright;

  @override
  String toString() {
    return jsonEncode(this);
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'authors': authors,
        'types': types,
        'status': status,
        'last_update_chapter_name': lastUpdateChapterName,
        'last_update_chapter_id': lastUpdateChapterId,
        'last_updatetime': lastUpdatetime,
        'cover': cover,
        'comic_py': comicPy,
        'isFee': isFee,
        'hotNum': hotNum,
        'authorTag': authorTag,
        'authorTagList': authorTagList,
        'copyright': copyright,
      };
}

class AuthorTag {
  AuthorTag({
    this.id,
    this.tagName,
    this.tagPy,
  });

  factory AuthorTag.fromJson(Map<String, dynamic> json) => AuthorTag(
        id: asNullableInt(json['id']),
        tagName: asNullableString(json['tagName']),
        tagPy: asNullableString(json['tagPy']),
      );

  int? id;
  String? tagName;
  String? tagPy;

  @override
  String toString() {
    return jsonEncode(this);
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'tagName': tagName,
        'tagPy': tagPy,
      };
}

/// Backward-compatible alias for deduplicated AuthorTag class.
typedef AuthorTagList = AuthorTag;
