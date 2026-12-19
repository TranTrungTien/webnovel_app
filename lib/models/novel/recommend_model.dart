import 'dart:convert';

import 'package:zai_x/models/json_utils.dart';
import 'package:zai_x/models/novel/metadata_field.dart';

class NovelRecommendModel {
  NovelRecommendModel({
    required this.categoryId,
    required this.title,
    required this.sort,
    required this.data,
    this.sectionId,
    this.layout,
    this.moreFeedId,
    this.chips = const [],
  });

  factory NovelRecommendModel.fromJson(Map<String, dynamic> json) {
    final more = asJsonMap(json['more']);
    final data = asJsonList(json['data'])
        .whereType<Map>()
        .map((item) => NovelRecommendItemModel.fromJson(asJsonMap(item)))
        .toList();

    return NovelRecommendModel(
      categoryId: asInt(json['category_id']),
      title: asString(json['title']),
      sort: asInt(json['sort']),
      data: data,
      sectionId: asNullableString(json['id']),
      layout: asNullableString(json['layout']),
      moreFeedId: asNullableString(more['feed_id']),
      chips: asJsonList(json['chips'])
          .whereType<Map>()
          .map((item) => HomeGenreChipModel.fromJson(asJsonMap(item)))
          .toList(),
    );
  }

  int categoryId;
  String title;
  int sort;
  List<NovelRecommendItemModel> data;
  String? sectionId;
  String? layout;
  String? moreFeedId;
  List<HomeGenreChipModel> chips;

  @override
  String toString() {
    return jsonEncode(this);
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'category_id': categoryId,
        'title': title,
        'sort': sort,
        'data': data,
        'id': sectionId,
        'layout': layout,
        'more': moreFeedId == null ? null : {'feed_id': moreFeedId},
        'chips': chips,
      };
}

class HomeGenreChipModel {
  const HomeGenreChipModel({
    required this.id,
    required this.label,
    required this.query,
  });

  factory HomeGenreChipModel.fromJson(Map<String, dynamic> json) =>
      HomeGenreChipModel(
        id: asString(json['id']),
        label: asString(json['label']),
        query: asString(json['query']),
      );

  final String id;
  final String label;
  final String query;
}

class NovelRecommendItemModel {
  NovelRecommendItemModel({
    required this.cover,
    required this.title,
    this.subTitle,
    this.type,
    this.url,
    required this.objId,
    this.novelId,
    this.legacyId,
    this.dataOrigin,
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
        novelId: asNullableString(json['novel_id']),
        legacyId: asNullableInt(json['legacy_id']),
        dataOrigin: asNullableString(json['data_origin']),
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
  String? novelId;
  int? legacyId;
  String? dataOrigin;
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
        'novel_id': novelId,
        'legacy_id': legacyId,
        'data_origin': dataOrigin,
        'status': status,
        'metadata': metadata,
      };
}
