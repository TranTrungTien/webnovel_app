import 'dart:convert';

import 'package:zai_x/models/json_utils.dart';

class ComicRelatedModel {
  ComicRelatedModel({
    required this.authorComics,
    required this.themeComics,
    required this.novels,
  });

  factory ComicRelatedModel.fromJson(Map<String, dynamic> json) {
    final authorComics = asJsonList(json['author_comics'])
        .whereType<Map>()
        .map((e) => ComicRelatedAuthorModel.fromJson(asJsonMap(e)))
        .toList();
    final themeComics = asJsonList(json['theme_comics'])
        .whereType<Map>()
        .map((e) => ComicRelatedItemModel.fromJson(asJsonMap(e)))
        .toList();
    final novels = asJsonList(json['novels'])
        .whereType<Map>()
        .map((e) => ComicRelatedItemModel.fromJson(asJsonMap(e)))
        .toList();

    return ComicRelatedModel(
      authorComics: authorComics,
      themeComics: themeComics,
      novels: novels,
    );
  }

  List<ComicRelatedAuthorModel> authorComics;
  List<ComicRelatedItemModel> themeComics;
  List<ComicRelatedItemModel> novels;

  @override
  String toString() {
    return jsonEncode(this);
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'author_comics': authorComics,
        'theme_comics': themeComics,
        'novels': novels,
      };
}

class ComicRelatedAuthorModel {
  ComicRelatedAuthorModel({
    required this.authorName,
    required this.authorId,
    required this.data,
  });

  factory ComicRelatedAuthorModel.fromJson(Map<String, dynamic> json) {
    final data = asJsonList(json['data'])
        .whereType<Map>()
        .map((e) => ComicRelatedItemModel.fromJson(asJsonMap(e)))
        .toList();
    return ComicRelatedAuthorModel(
      authorName: asString(json['author_name']),
      authorId: asInt(json['author_id']),
      data: data,
    );
  }

  String authorName;
  int authorId;
  List<ComicRelatedItemModel> data;

  @override
  String toString() {
    return jsonEncode(this);
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'author_name': authorName,
        'author_id': authorId,
        'data': data,
      };
}

class ComicRelatedItemModel {
  ComicRelatedItemModel({
    required this.id,
    required this.name,
    required this.cover,
    required this.status,
  });

  factory ComicRelatedItemModel.fromJson(Map<String, dynamic> json) =>
      ComicRelatedItemModel(
        id: asInt(json['id']),
        name: asString(json['name']),
        cover: asString(json['cover']),
        status: asString(json['status']),
      );

  int id;
  String name;
  String cover;
  String status;

  @override
  String toString() {
    return jsonEncode(this);
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'cover': cover,
        'status': status,
      };
}
