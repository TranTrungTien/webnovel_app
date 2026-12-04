import 'dart:convert';

import 'package:zai_x/models/json_utils.dart';

class NovelCategoryModel {
  NovelCategoryModel({
    required this.tagId,
    required this.title,
    required this.cover,
  });

  factory NovelCategoryModel.fromJson(Map<String, dynamic> json) =>
      NovelCategoryModel(
        tagId: asInt(json['tagId'] ?? json['tag_id']),
        title: asString(json['title']),
        cover: asString(json['cover']),
      );

  int tagId;
  String title;
  String cover;

  @override
  String toString() {
    return jsonEncode(this);
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'tagId': tagId,
        'title': title,
        'cover': cover,
      };
}
