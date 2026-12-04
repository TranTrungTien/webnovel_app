import 'dart:convert';

import 'package:zai_x/models/json_utils.dart';

class ComicDetailModel {
  ComicDetailModel({
    required this.data,
    required this.readingRecord,
  });

  factory ComicDetailModel.fromJson(Map<String, dynamic> json) =>
      ComicDetailModel(
        data: ComicDetailDataModel.fromJson(asJsonMap(json['data'])),
        readingRecord: ComicDetailReadingRecordModel.fromJson(
            asJsonMap(json['readingRecord'])),
      );

  ComicDetailDataModel data;
  ComicDetailReadingRecordModel readingRecord;

  @override
  String toString() {
    return jsonEncode(this);
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'data': data,
        'readingRecord': readingRecord,
      };
}

class ComicDetailDataModel {
  ComicDetailDataModel({
    required this.id,
    required this.title,
    this.direction,
    this.islong,
    this.cover,
    this.description,
    this.lastUpdatetime,
    this.lastUpdateChapterName,
    this.firstLetter,
    this.comicPy,
    this.lastUpdateChapterId,
    this.types,
    this.status,
    this.authors,
    this.chapters,
    this.dhUrlLinks,
    this.hidden,
    this.canRead,
  });

  factory ComicDetailDataModel.fromJson(Map<String, dynamic> json) {
    List<ComicDetailDataTagModel>? parseTags(dynamic raw) {
      if (raw is! List) return null;
      return raw
          .whereType<Map>()
          .map((e) => ComicDetailDataTagModel.fromJson(asJsonMap(e)))
          .toList();
    }

    final chapters = json['chapters'] is List
        ? asJsonList(json['chapters'])
            .whereType<Map>()
            .map((e) => ComicDetailChapterModel.fromJson(asJsonMap(e)))
            .toList()
        : null;

    final dhUrlLinks = json['dh_url_links'] is List
        ? asJsonList(json['dh_url_links'])
            .whereType<Map>()
            .map((e) => DhUrlLinks.fromJson(asJsonMap(e)))
            .toList()
        : null;

    return ComicDetailDataModel(
      id: asInt(json['id']),
      title: asString(json['title']),
      direction: asNullableInt(json['direction']),
      islong: asNullableInt(json['islong']),
      cover: asNullableString(json['cover']),
      description: asNullableString(json['description']),
      lastUpdatetime: asNullableInt(json['last_updatetime']),
      lastUpdateChapterName: asNullableString(json['last_update_chapter_name']),
      firstLetter: asNullableString(json['first_letter']),
      comicPy: asNullableString(json['comic_py']),
      lastUpdateChapterId: asNullableInt(json['last_update_chapter_id']),
      types: parseTags(json['types']),
      status: parseTags(json['status']),
      authors: parseTags(json['authors']),
      chapters: chapters,
      dhUrlLinks: dhUrlLinks,
      hidden: asNullableInt(json['hidden']),
      canRead: asT<bool?>(json['canRead']),
    );
  }

  int id;
  String title;
  int? direction;
  int? islong;
  String? cover;
  String? description;
  int? lastUpdatetime;
  String? lastUpdateChapterName;
  String? firstLetter;
  String? comicPy;
  int? lastUpdateChapterId;
  List<ComicDetailDataTagModel>? types;
  List<ComicDetailDataTagModel>? status;
  List<ComicDetailDataTagModel>? authors;
  List<ComicDetailChapterModel>? chapters;
  List<DhUrlLinks>? dhUrlLinks;
  int? hidden;
  bool? canRead;

  @override
  String toString() {
    return jsonEncode(this);
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'direction': direction,
        'islong': islong,
        'cover': cover,
        'description': description,
        'last_updatetime': lastUpdatetime,
        'last_update_chapter_name': lastUpdateChapterName,
        'first_letter': firstLetter,
        'comic_py': comicPy,
        'last_update_chapter_id': lastUpdateChapterId,
        'types': types,
        'status': status,
        'authors': authors,
        'chapters': chapters,
        'dh_url_links': dhUrlLinks,
        'hidden': hidden,
        'canRead': canRead,
      };
}

class ComicDetailDataTagModel {
  ComicDetailDataTagModel({
    required this.tagId,
    required this.tagName,
  });

  factory ComicDetailDataTagModel.fromJson(Map<String, dynamic> json) =>
      ComicDetailDataTagModel(
        tagId: asInt(json['tag_id']),
        tagName: asString(json['tag_name']),
      );

  int tagId;
  String tagName;

  @override
  String toString() {
    return jsonEncode(this);
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'tag_id': tagId,
        'tag_name': tagName,
      };
}

class ComicDetailChapterModel {
  ComicDetailChapterModel({
    this.title,
    this.data,
  });

  factory ComicDetailChapterModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is List
        ? asJsonList(json['data'])
            .whereType<Map>()
            .map((e) => ComicDetailChapterDataModel.fromJson(asJsonMap(e)))
            .toList()
        : null;
    return ComicDetailChapterModel(
      title: asNullableString(json['title']),
      data: data,
    );
  }

  String? title;
  List<ComicDetailChapterDataModel>? data;

  @override
  String toString() {
    return jsonEncode(this);
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'title': title,
        'data': data,
      };
}

class ComicDetailChapterDataModel {
  ComicDetailChapterDataModel({
    required this.chapterId,
    required this.chapterTitle,
    this.updatetime,
    required this.chapterOrder,
  });

  factory ComicDetailChapterDataModel.fromJson(Map<String, dynamic> json) =>
      ComicDetailChapterDataModel(
        chapterId: asInt(json['chapter_id']),
        chapterTitle: asString(json['chapter_title']),
        updatetime: asNullableInt(json['updatetime']),
        chapterOrder: asInt(json['chapter_order']),
      );

  int chapterId;
  String chapterTitle;
  int? updatetime;
  int chapterOrder;

  @override
  String toString() {
    return jsonEncode(this);
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'chapter_id': chapterId,
        'chapter_title': chapterTitle,
        'updatetime': updatetime,
        'chapter_order': chapterOrder,
      };
}

class DhUrlLinks {
  DhUrlLinks({
    this.title,
  });

  factory DhUrlLinks.fromJson(Map<String, dynamic> json) => DhUrlLinks(
        title: asNullableString(json['title']),
      );

  String? title;

  @override
  String toString() {
    return jsonEncode(this);
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'title': title,
      };
}

class ComicDetailReadingRecordModel {
  ComicDetailReadingRecordModel({
    this.typeName,
    this.uid,
    this.source,
    this.bizId,
    this.chapterId,
    this.viewingTime,
    this.record,
    this.volumeId,
    this.totalNum,
    this.chapterName,
    this.volumeName,
  });

  factory ComicDetailReadingRecordModel.fromJson(Map<String, dynamic> json) =>
      ComicDetailReadingRecordModel(
        typeName: asNullableString(json['type_name']),
        uid: asNullableInt(json['uid']),
        source: asNullableInt(json['source']),
        bizId: asNullableInt(json['biz_id']),
        chapterId: asNullableInt(json['chapter_id']),
        viewingTime: asNullableInt(json['viewing_time']),
        record: asNullableInt(json['record']),
        volumeId: asNullableInt(json['volume_id']),
        totalNum: asNullableInt(json['total_num']),
        chapterName: asNullableString(json['chapter_name']),
        volumeName: asNullableString(json['volume_name']),
      );

  String? typeName;
  int? uid;
  int? source;
  int? bizId;
  int? chapterId;
  int? viewingTime;
  int? record;
  int? volumeId;
  int? totalNum;
  String? chapterName;
  String? volumeName;

  @override
  String toString() {
    return jsonEncode(this);
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'type_name': typeName,
        'uid': uid,
        'source': source,
        'biz_id': bizId,
        'chapter_id': chapterId,
        'viewing_time': viewingTime,
        'record': record,
        'volume_id': volumeId,
        'total_num': totalNum,
        'chapter_name': chapterName,
        'volume_name': volumeName,
      };
}
