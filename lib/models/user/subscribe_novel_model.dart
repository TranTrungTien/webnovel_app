import 'dart:convert';

import 'package:get/get.dart';
import 'package:zai_x/models/json_utils.dart';

class UserSubscribeNovelModel {
  UserSubscribeNovelModel({
    required this.id,
    required this.title,
    this.cover,
    this.subReaded,
    this.lastUpdateChapterId,
    this.lastUpdateChapterName,
    this.lastUpdateTime = 0,
    this.comicPy,
    this.status,
    required this.readingRecord,
    required this.hasNew,
  });

  factory UserSubscribeNovelModel.fromJson(Map<String, dynamic> json) =>
      UserSubscribeNovelModel(
        id: asInt(json['id']),
        title: asString(json['title']),
        cover: asNullableString(json['cover']),
        subReaded: asNullableInt(json['sub_readed']),
        lastUpdateChapterId: asNullableInt(json['last_update_chapter_id']),
        lastUpdateChapterName:
            asNullableString(json['last_update_chapter_name']),
        lastUpdateTime:
            asInt(json['last_update_time'] ?? json['last_updatetime']),
        comicPy: asNullableString(json['comic_py']),
        status: asNullableString(json['status']),
        readingRecord: UserSubscribeNovelReadingRecordModel.fromJson(
            asJsonMap(json['readingRecord'])),
        hasNew: (asNullableInt(json['sub_readed']) == 0).obs,
      );

  int id;
  String title;
  String? cover;
  int? subReaded;
  int? lastUpdateChapterId;
  String? lastUpdateChapterName;
  int lastUpdateTime;
  String? comicPy;
  String? status;
  UserSubscribeNovelReadingRecordModel readingRecord;

  var isChecked = false.obs;
  var hasNew = false.obs;

  int get updateSortKey =>
      lastUpdateTime > 0 ? lastUpdateTime : (lastUpdateChapterId ?? 0);

  @override
  String toString() {
    return jsonEncode(this);
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'cover': cover,
        'sub_readed': subReaded,
        'last_update_chapter_id': lastUpdateChapterId,
        'last_update_chapter_name': lastUpdateChapterName,
        'last_update_time': lastUpdateTime,
        'comic_py': comicPy,
        'status': status,
        'readingRecord': readingRecord,
      };
}

class UserSubscribeNovelReadingRecordModel {
  UserSubscribeNovelReadingRecordModel({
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

  factory UserSubscribeNovelReadingRecordModel.fromJson(
          Map<String, dynamic> json) =>
      UserSubscribeNovelReadingRecordModel(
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
