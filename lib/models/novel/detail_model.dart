import 'dart:convert';

import 'package:zai_x/models/json_utils.dart';

class NovelMetadataField {
  const NovelMetadataField({
    required this.key,
    required this.label,
    required this.type,
    required this.value,
    this.unit,
  });

  factory NovelMetadataField.fromJson(Map<String, dynamic> json) {
    final rawValue = json['value'];
    final value = rawValue is List
        ? rawValue
            .map((item) => item?.toString() ?? '')
            .where((item) => item.isNotEmpty)
            .toList()
        : rawValue is String || rawValue is num
            ? rawValue
            : null;
    return NovelMetadataField(
      key: asString(json['key']),
      label: asString(json['label']),
      type: asString(json['type'], defaultValue: 'text'),
      value: value,
      unit: asNullableString(json['unit']),
    );
  }

  final String key;
  final String label;
  final String type;
  final Object? value;
  final String? unit;

  Map<String, dynamic> toJson() => {
        'key': key,
        'label': label,
        'type': type,
        'value': value,
        if (unit != null) 'unit': unit,
      };
}

class NovelDetailModel {
  NovelDetailModel({
    required this.data,
    required this.readingRecord,
  });

  factory NovelDetailModel.fromJson(Map<String, dynamic> json) =>
      NovelDetailModel(
        data: NovelDetailDataModel.fromJson(asJsonMap(json['data'])),
        readingRecord: NovelDetailReadingRecordModel.fromJson(
            asJsonMap(json['readingRecord'])),
      );

  NovelDetailDataModel data;
  NovelDetailReadingRecordModel readingRecord;

  @override
  String toString() {
    return jsonEncode(this);
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'data': data,
        'readingRecord': readingRecord,
      };
}

class NovelDetailDataModel {
  NovelDetailDataModel({
    required this.novelId,
    required this.name,
    required this.zone,
    required this.status,
    required this.lastUpdateVolumeName,
    required this.lastUpdateChapterName,
    required this.lastUpdateVolumeId,
    required this.lastUpdateChapterId,
    required this.lastUpdateTime,
    required this.cover,
    required this.hotHits,
    required this.wordCount,
    required this.chapterCount,
    required this.subscribeNum,
    required this.introduction,
    required this.types,
    required this.authors,
    required this.firstLetter,
    required this.volume,
    required this.metadata,
  });

  factory NovelDetailDataModel.fromJson(Map<String, dynamic> json) {
    final volume = asJsonList(json['volume'])
        .whereType<Map>()
        .map((e) => Volume.fromJson(asJsonMap(e)))
        .toList();

    final novelId = asInt(json['novel_id']);
    final name = asString(json['name']);
    final status = asString(json['status']);
    final lastUpdateVolumeName = asString(json['last_update_volume_name']);
    final lastUpdateChapterName = asString(json['last_update_chapter_name']);
    final lastUpdateTime = asInt(json['last_update_time']);
    final wordCount = asInt(json['word_count']);
    final chapterCount = asNullableInt(json['chapter_count']) ??
        volume.fold<int>(0, (sum, item) => sum + item.sumChapters);
    final introduction = asString(json['introduction']);
    final types = asJsonList(json['types'])
        .where((e) => e != null)
        .map((e) => e.toString())
        .toList();
    final authors = asString(json['authors']);
    final metadata = json.containsKey('metadata')
        ? asJsonList(json['metadata'])
            .whereType<Map>()
            .map((item) => NovelMetadataField.fromJson(asJsonMap(item)))
            .where((item) => item.value != null)
            .toList()
        : _legacyNovelMetadata(
            authors: authors,
            types: types,
            status: status,
            latestChapter: lastUpdateChapterName,
            updatedAt: lastUpdateTime,
            wordCount: wordCount,
            chapterCount: chapterCount,
            description: introduction,
          );

    return NovelDetailDataModel(
      novelId: novelId,
      name: name,
      zone: asString(json['zone']),
      status: status,
      lastUpdateVolumeName: lastUpdateVolumeName,
      lastUpdateChapterName: lastUpdateChapterName,
      lastUpdateVolumeId: asInt(json['last_update_volume_id']),
      lastUpdateChapterId: asInt(json['last_update_chapter_id']),
      lastUpdateTime: lastUpdateTime,
      cover: asString(json['cover']),
      hotHits: asInt(json['hot_hits']),
      wordCount: wordCount,
      chapterCount: chapterCount,
      subscribeNum: asInt(json['sub_nums'] ?? json['subscribe_num']),
      introduction: introduction,
      types: types,
      authors: authors,
      firstLetter: asString(json['first_letter']),
      volume: volume,
      metadata: metadata,
    );
  }

  int novelId;
  String name;
  String zone;
  String status;
  String lastUpdateVolumeName;
  String lastUpdateChapterName;
  int lastUpdateVolumeId;
  int lastUpdateChapterId;
  int lastUpdateTime;
  String cover;
  int hotHits;
  int wordCount;
  int chapterCount;
  int subscribeNum;
  String introduction;
  List<String> types;
  String authors;
  String firstLetter;
  List<Volume> volume;
  List<NovelMetadataField> metadata;

  @override
  String toString() {
    return jsonEncode(this);
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'novel_id': novelId,
        'name': name,
        'zone': zone,
        'status': status,
        'last_update_volume_name': lastUpdateVolumeName,
        'last_update_chapter_name': lastUpdateChapterName,
        'last_update_volume_id': lastUpdateVolumeId,
        'last_update_chapter_id': lastUpdateChapterId,
        'last_update_time': lastUpdateTime,
        'cover': cover,
        'hot_hits': hotHits,
        'word_count': wordCount,
        'chapter_count': chapterCount,
        'sub_nums': subscribeNum,
        'introduction': introduction,
        'types': types,
        'authors': authors,
        'first_letter': firstLetter,
        'volume': volume,
        'metadata': metadata,
      };
}

List<NovelMetadataField> _legacyNovelMetadata({
  required String authors,
  required List<String> types,
  required String status,
  required String latestChapter,
  required int updatedAt,
  required int wordCount,
  required int chapterCount,
  required String description,
}) {
  final fields = <NovelMetadataField>[];
  void add(String key, String label, String type, Object? value,
      {String? unit}) {
    if (value == null) return;
    if (value is String && value.trim().isEmpty) return;
    if (value is num && value <= 0) return;
    if (value is List && value.isEmpty) return;
    fields.add(NovelMetadataField(
      key: key,
      label: label,
      type: type,
      value: value,
      unit: unit,
    ));
  }

  add('author', '作者', 'text', authors);
  add('genres', '题材', 'tags', types);
  add('status', '状态', 'text', status);
  add('latest_chapter', '最新章节', 'text', latestChapter);
  add('updated_at', '更新时间', 'date', updatedAt > 0 ? updatedAt : null);
  add('word_count', '字数', 'number', wordCount, unit: '字');
  add('chapter_count', '章节数', 'number', chapterCount, unit: '章');
  add('description', '简介', 'long_text', description);
  return fields;
}

class Volume {
  Volume({
    required this.volumeId,
    required this.lnovelId,
    required this.volumeName,
    required this.volumeOrder,
    required this.addtime,
    required this.sumChapters,
  });

  factory Volume.fromJson(Map<String, dynamic> json) => Volume(
        volumeId: asInt(json['volume_id']),
        lnovelId: asInt(json['lnovel_id']),
        volumeName: asString(json['volume_name']),
        volumeOrder: asInt(json['volume_order']),
        addtime: asInt(json['addtime']),
        sumChapters: asInt(json['sum_chapters']),
      );

  int volumeId;
  int lnovelId;
  String volumeName;
  int volumeOrder;
  int addtime;
  int sumChapters;

  @override
  String toString() {
    return jsonEncode(this);
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'volume_id': volumeId,
        'lnovel_id': lnovelId,
        'volume_name': volumeName,
        'volume_order': volumeOrder,
        'addtime': addtime,
        'sum_chapters': sumChapters,
      };
}

class NovelDetailReadingRecordModel {
  NovelDetailReadingRecordModel({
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

  factory NovelDetailReadingRecordModel.fromJson(Map<String, dynamic> json) =>
      NovelDetailReadingRecordModel(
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
