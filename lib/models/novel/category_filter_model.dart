import 'dart:convert';

import 'package:get/get.dart';
import 'package:zai_x/models/json_utils.dart';

class NovelCategoryFilterModel {
  NovelCategoryFilterModel({
    required this.title,
    required this.items,
  });

  factory NovelCategoryFilterModel.fromJson(Map<String, dynamic> json) {
    final items = asJsonList(json['items'])
        .whereType<Map>()
        .map((item) => NovelCategoryFilterItemModel.fromJson(asJsonMap(item)))
        .toList();
    return NovelCategoryFilterModel(
      title: asString(json['title']),
      items: items,
    );
  }

  String title;
  List<NovelCategoryFilterItemModel> items;
  var selectId = 0.obs;

  @override
  String toString() {
    return jsonEncode(this);
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'title': title,
        'items': items,
      };
}

class NovelCategoryFilterItemModel {
  NovelCategoryFilterItemModel({
    required this.tagId,
    required this.tagName,
  });

  factory NovelCategoryFilterItemModel.fromJson(Map<String, dynamic> json) =>
      NovelCategoryFilterItemModel(
        tagId: asInt(json['tagId'] ?? json['tag_id']),
        tagName: asString(json['title'] ?? json['tag_name']),
      );

  int tagId;
  String tagName;

  @override
  String toString() {
    return jsonEncode(this);
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'tagId': tagId,
        'title': tagName,
      };
}
