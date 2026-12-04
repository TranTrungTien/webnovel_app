import 'dart:convert';

import 'package:zai_x/models/json_utils.dart';

class ComicRecommendModel {
  ComicRecommendModel({
    required this.categoryId,
    required this.title,
    required this.sort,
    required this.data,
  });

  factory ComicRecommendModel.fromJson(Map<String, dynamic> json) {
    final data = asJsonList(json['data'])
        .whereType<Map>()
        .map((item) => ComicRecommendItemModel.fromJson(asJsonMap(item)))
        .toList();
    return ComicRecommendModel(
      categoryId: asInt(json['category_id']),
      title: asString(json['title']),
      sort: asInt(json['sort']),
      data: data,
    );
  }

  int categoryId;
  String title;
  int sort;
  List<ComicRecommendItemModel> data;
  int page = 1;

  @override
  String toString() => jsonEncode(this);

  Map<String, dynamic> toJson() => <String, dynamic>{
        'category_id': categoryId,
        'title': title,
        'sort': sort,
        'data': data,
      };
}

class ComicRecommendItemModel {
  ComicRecommendItemModel({
    required this.cover,
    required this.title,
    this.subTitle,
    this.type,
    this.url,
    required this.objId,
    this.status,
    this.id,
  });

  factory ComicRecommendItemModel.fromJson(Map<String, dynamic> json) =>
      ComicRecommendItemModel(
        id: asNullableInt(json['id']),
        cover: asString(json['cover']),
        title: asString(json['title']),
        subTitle: asNullableString(json['sub_title']),
        type: asNullableInt(json['type']),
        url: asNullableString(json['url']),
        objId: asNullableInt(json['obj_id']),
        status: asNullableString(json['status']),
      );

  int? id;
  String cover;
  String title;
  String? subTitle;
  int? type;
  String? url;
  int? objId;
  String? status;

  @override
  String toString() => jsonEncode(this);

  Map<String, dynamic> toJson() => <String, dynamic>{
        'cover': cover,
        'title': title,
        'sub_title': subTitle,
        'type': type,
        'url': url,
        'obj_id': objId,
        'status': status,
      };
}
