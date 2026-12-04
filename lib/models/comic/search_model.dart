import 'dart:convert';

import 'package:zai_x/models/json_utils.dart';

class ComicSearchModel {
  ComicSearchModel({
    required this.id,
    this.authors,
    this.copyright,
    this.cover,
    this.hotHits,
    this.lastName,
    this.status,
    required this.title,
    this.types,
    this.aliasName,
    this.comicPy,
  });

  factory ComicSearchModel.fromJson(Map<String, dynamic> json) =>
      ComicSearchModel(
        id: asInt(json['id']),
        authors: asNullableString(json['authors']),
        copyright: asNullableInt(json['copyright']),
        cover: asNullableString(json['cover']),
        hotHits: asNullableInt(json['hot_hits']),
        lastName: asNullableString(json['last_name']),
        status: asNullableString(json['status']),
        title: asString(json['title']),
        types: asNullableString(json['types']),
        aliasName: asNullableString(json['alias_name']),
        comicPy: asNullableString(json['comic_py']),
      );

  int id;
  String? authors;
  int? copyright;
  String? cover;
  int? hotHits;
  String? lastName;
  String? status;
  String title;
  String? types;
  String? aliasName;
  String? comicPy;

  @override
  String toString() => jsonEncode(this);

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'authors': authors,
        'copyright': copyright,
        'cover': cover,
        'hot_hits': hotHits,
        'last_name': lastName,
        'status': status,
        'title': title,
        'types': types,
        'alias_name': aliasName,
        'comic_py': comicPy,
      };
}
