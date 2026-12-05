import 'dart:convert';

import 'package:zai_x/models/json_utils.dart';
import 'package:zai_x/models/novel/metadata_field.dart';

class NovelRecommendModel {
  NovelRecommendModel({
    required this.categoryId,
    required this.title,
    required this.sort,
    required this.data,
  });

  factory NovelRecommendModel.fromJson(Map<String, dynamic> json) {
    final data = asJsonList(json['data'])
        .whereType<Map>()
        .map((item) => NovelRecommendItemModel.fromJson(asJsonMap(item)))
        .toList();

    return NovelRecommendModel(
      categoryId: asInt(json['category_id']),
      title: asString(json['title']),
      sort: asInt(json['sort']),
      data: data,
    );
  }

  int categoryId;
  String title;
  int sort;
  List<NovelRecommendItemModel> data;

  @override
  String toString() {
    return jsonEncode(this);
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'category_id': categoryId,
        'title': title,
        'sort': sort,
        'data': data,
      };
}

class NovelRecommendItemModel {
  NovelRecommendItemModel({
    required this.cover,
    required this.title,
    this.subTitle,
    this.type,
    this.url,
    required this.objId,
    this.status,
    this.id,
    this.metadata = const [],
  });

  factory NovelRecommendItemModel.fromJson(Map<String, dynamic> json) =>
      NovelRecommendItemModel(
        id: asNullableInt(json['id']),
        cover: asString(json['cover']),
        title: asString(json['title']),
        subTitle: asNullableString(json['sub_title']),
        type: asNullableInt(json['type']),
        url: asNullableString(json['url']),
        objId: asNullableInt(json['obj_id']),
        status: asNullableString(json['status']),
        metadata: asJsonList(json['metadata'])
            .whereType<Map>()
            .map((item) => NovelMetadataField.fromJson(asJsonMap(item)))
            .where((item) => item.value != null)
            .toList(),
      );

  int? id;
  String cover;
  String title;
  String? subTitle;
  int? type;
  String? url;
  int? objId;
  String? status;
  List<NovelMetadataField> metadata;

  @override
  String toString() {
    return jsonEncode(this);
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'cover': cover,
        'title': title,
        'sub_title': subTitle,
        'type': type,
        'url': url,
        'obj_id': objId,
        'status': status,
        'metadata': metadata,
      };
}
