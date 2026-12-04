import 'dart:convert';

import 'package:zai_x/models/json_utils.dart';

class NovelLatestModel {
  NovelLatestModel({
    required this.id,
    required this.title,
    this.authors,
    this.cover,
    this.hotHits,
    this.lastName,
    this.status,
    this.types,
    this.synopsis,
    this.subNums,
  });

  factory NovelLatestModel.fromJson(Map<String, dynamic> json) =>
      NovelLatestModel(
        id: asInt(json['id']),
        title: asString(json['title']),
        authors: asNullableString(json['authors']),
        cover: asNullableString(json['cover']),
        hotHits: asNullableInt(json['hot_hits']),
        lastName: asNullableString(json['last_name']),
        status: asNullableString(json['status']),
        types: asNullableString(json['types']),
        synopsis: asNullableString(json['synopsis']),
        subNums: asNullableInt(json['sub_nums']),
      );

  int id;
  String title;
  String? authors;
  String? cover;
  int? hotHits;
  String? lastName;
  String? status;
  String? types;
  String? synopsis;
  int? subNums;

  @override
  String toString() {
    return jsonEncode(this);
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'authors': authors,
        'cover': cover,
        'hot_hits': hotHits,
        'last_name': lastName,
        'status': status,
        'types': types,
        'synopsis': synopsis,
        'sub_nums': subNums,
      };
}
