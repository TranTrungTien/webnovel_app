import 'dart:convert';

import 'package:get/get.dart';
import 'package:zai_x/models/json_utils.dart';

class UserSubscribeComicItemModel {
  UserSubscribeComicItemModel({
    required this.id,
    required this.title,
    required this.cover,
    required this.subReaded,
    required this.lastUpdateChapterId,
    required this.lastUpdateChapterName,
    required this.lastUpdateTime,
    required this.comicPy,
    required this.status,
    required this.readingRecord,
    required this.hasNew,
  });

  factory UserSubscribeComicItemModel.fromJson(Map<String, dynamic> json) =>
      UserSubscribeComicItemModel(
        id: asInt(json['id']),
        title: asString(json['title']),
        cover: asString(json['cover']),
        subReaded: asInt(json['sub_readed']),
        lastUpdateChapterId: asInt(json['last_update_chapter_id']),
        lastUpdateChapterName: asString(json['last_update_chapter_name']),
        lastUpdateTime: asInt(json['last_updatetime']),
        comicPy: asString(json['comic_py']),
        status: asString(json['status']),
        readingRecord: ReadingRecord.fromJson(asJsonMap(json['readingRecord'])),
        hasNew: (asInt(json['sub_readed']) == 0).obs,
      );

  int id;
  String title;
  String cover;
  int subReaded;
  int lastUpdateChapterId;
  String lastUpdateChapterName;
  int lastUpdateTime;
  String comicPy;
  String status;
  ReadingRecord readingRecord;

  var isChecked = false.obs;
  var hasNew = false.obs;

  int get updateSortKey =>
      lastUpdateTime > 0 ? lastUpdateTime : lastUpdateChapterId;

  @override
  String toString() => jsonEncode(this);

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'cover': cover,
        'sub_readed': subReaded,
        'last_update_chapter_id': lastUpdateChapterId,
        'last_update_chapter_name': lastUpdateChapterName,
        'last_updatetime': lastUpdateTime,
        'comic_py': comicPy,
        'status': status,
        'readingRecord': readingRecord,
      };
}

class ReadingRecord {
  ReadingRecord({
    required this.typeName,
    required this.uid,
    required this.source,
    required this.bizId,
    required this.chapterId,
    required this.viewingTime,
    required this.record,
    required this.volumeId,
    required this.totalNum,
    required this.chapterName,
    required this.volumeName,
  });

  factory ReadingRecord.fromJson(Map<String, dynamic> json) => ReadingRecord(
        typeName: asString(json['type_name']),
        uid: asInt(json['uid']),
        source: asInt(json['source']),
        bizId: asInt(json['biz_id']),
        chapterId: asInt(json['chapter_id']),
        viewingTime: asInt(json['viewing_time']),
        record: asInt(json['record']),
        volumeId: asInt(json['volume_id']),
        totalNum: asInt(json['total_num']),
        chapterName: asString(json['chapter_name']),
        volumeName: asString(json['volume_name']),
      );

  String typeName;
  int uid;
  int source;
  int bizId;
  int chapterId;
  int viewingTime;
  int record;
  int volumeId;
  int totalNum;
  String chapterName;
  String volumeName;

  @override
  String toString() => jsonEncode(this);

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
