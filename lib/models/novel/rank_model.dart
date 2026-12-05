import 'dart:convert';

import 'package:zai_x/models/json_utils.dart';
import 'package:zai_x/models/novel/metadata_field.dart';

class NovelRankModel {
  NovelRankModel({
    required this.id,
    required this.title,
    required this.authors,
    required this.cover,
    required this.hotHits,
    required this.lastName,
    required this.lastUpdateVolumeName,
    required this.lastUpdateVolumeId,
    required this.lastUpdateChapterName,
    required this.lastUpdateChapterId,
    required this.status,
    required this.typesText,
    required this.subNums,
    this.lastUpdateTime = 0,
    this.metadata = const [],
  });

  factory NovelRankModel.fromJson(Map<String, dynamic> json) {
    return NovelRankModel(
      id: asInt(json['id']),
      title: asString(json['title']),
      authors: asString(json['authors']),
      cover: asString(json['cover']),
      hotHits: asInt(json['hot_hits']),
      lastName: asString(json['last_name']),
      lastUpdateVolumeName: asString(json['last_update_volume_name']),
      lastUpdateVolumeId: asInt(json['last_update_volume_id']),
      lastUpdateChapterName: asString(json['last_update_chapter_name']),
      lastUpdateChapterId: asInt(json['last_update_chapter_id']),
      status: asString(json['status']),
      typesText: asString(json['types']),
      subNums: asInt(json['sub_nums']),
      lastUpdateTime: asInt(json['last_update_time']),
      metadata: _readMetadata(json['metadata']),
    );
  }

  int id;
  String title;
  String authors;
  String cover;
  int hotHits;
  String lastName;
  String lastUpdateVolumeName;
  int lastUpdateVolumeId;
  String lastUpdateChapterName;
  int lastUpdateChapterId;
  String status;
  String typesText;
  int subNums;
  int lastUpdateTime;
  List<NovelMetadataField> metadata;

  String get name => title;

  List<String> get types => typesText
      .split('/')
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList();

  int get subscribeAmount => subNums;

  @override
  String toString() => jsonEncode(this);

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'authors': authors,
        'cover': cover,
        'hot_hits': hotHits,
        'last_name': lastName,
        'last_update_volume_name': lastUpdateVolumeName,
        'last_update_volume_id': lastUpdateVolumeId,
        'last_update_chapter_name': lastUpdateChapterName,
        'last_update_chapter_id': lastUpdateChapterId,
        'status': status,
        'types': typesText,
        'sub_nums': subNums,
        'last_update_time': lastUpdateTime,
        'metadata': metadata,
      };
}

List<NovelMetadataField> _readMetadata(dynamic value) => asJsonList(value)
    .whereType<Map>()
    .map((item) => NovelMetadataField.fromJson(asJsonMap(item)))
    .where((item) => item.value != null)
    .toList();
