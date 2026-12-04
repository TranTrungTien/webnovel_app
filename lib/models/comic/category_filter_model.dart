import 'dart:convert';

import 'package:get/get.dart';
import 'package:zai_x/models/comic/comic_tag_table.g.dart';
import 'package:zai_x/models/json_utils.dart';

class ComicCategoryFilterModel {
  ComicCategoryFilterModel({
    required this.title,
    required this.items,
    this.dimension = 0,
  });

  factory ComicCategoryFilterModel.fromJson(Map<String, dynamic> json) {
    final items = asJsonList(json['items'])
        .whereType<Map>()
        .map((item) => ComicCategoryFilterItemModel.fromJson(asJsonMap(item)))
        .toList();
    return ComicCategoryFilterModel(
      title: asString(json['title']),
      items: items,
      dimension: asInt(json['dimension']),
    );
  }

  String title;
  List<ComicCategoryFilterItemModel> items;

  /// 分组维度，取值见 [ComicTagDimension]，本地排序分组用 [kComicSortDimension]
  int dimension;

  var selectId = 0.obs;

  /// 当前选中项
  ComicCategoryFilterItemModel? get selected =>
      items.firstWhereOrNull((x) => x.tagId == selectId.value);

  @override
  String toString() {
    return jsonEncode(this);
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'title': title,
        'items': items,
        'dimension': dimension,
      };
}

class ComicCategoryFilterItemModel {
  ComicCategoryFilterItemModel({
    required this.tagId,
    required this.tagName,
  });

  factory ComicCategoryFilterItemModel.fromJson(Map<String, dynamic> json) =>
      ComicCategoryFilterItemModel(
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
