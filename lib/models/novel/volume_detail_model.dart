import 'dart:convert';

import 'package:zai_x/models/json_utils.dart';

class NovelVolumeDetailModel {
  NovelVolumeDetailModel({
    required this.volumeId,
    required this.volumeName,
    required this.volumeOrder,
    required this.chapters,
  });

  factory NovelVolumeDetailModel.fromJson(Map<String, dynamic> json) {
    final chapters = asJsonList(json['chapters'])
        .whereType<Map>()
        .map((item) => NovelVolumeDetailChapterModel.fromJson(asJsonMap(item)))
        .toList();
    return NovelVolumeDetailModel(
      volumeId: asInt(json['volume_id']),
      volumeName: asString(json['volume_name']),
      volumeOrder: asInt(json['volume_order']),
      chapters: chapters,
    );
  }

  int volumeId;
  String volumeName;
  int volumeOrder;
  List<NovelVolumeDetailChapterModel> chapters;

  @override
  String toString() {
    return jsonEncode(this);
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'volume_id': volumeId,
        'volume_name': volumeName,
        'volume_order': volumeOrder,
        'chapters': chapters,
      };
}

class NovelChapterPage {
  NovelChapterPage({
    required this.volumes,
    required this.page,
    required this.pageSize,
    required this.total,
    required this.hasMore,
  });

  final List<NovelVolumeDetailModel> volumes;
  final int page;
  final int pageSize;
  final int total;
  final bool hasMore;

  factory NovelChapterPage.fromJson(Map<String, dynamic> json) {
    final data = asJsonList(json['data']);
    final pagination = asJsonMap(json['pagination']);
    final volumes = data
        .whereType<Map>()
        .map((e) => NovelVolumeDetailModel.fromJson(asJsonMap(e)))
        .toList();
    return NovelChapterPage(
      volumes: volumes,
      page: asInt(pagination['page'], defaultValue: 1),
      pageSize: asInt(pagination['page_size'], defaultValue: 50),
      total: asNullableInt(pagination['total']) ??
          volumes.fold<int>(0, (sum, volume) => sum + volume.chapters.length),
      hasMore: asBool(pagination['has_more']),
    );
  }
}

class NovelVolumeDetailChapterModel {
  NovelVolumeDetailChapterModel({
    required this.chapterId,
    required this.chapterName,
    required this.chapterOrder,
  });

  factory NovelVolumeDetailChapterModel.fromJson(Map<String, dynamic> json) =>
      NovelVolumeDetailChapterModel(
        chapterId: asInt(json['chapter_id']),
        chapterName: asString(json['chapter_name']),
        chapterOrder: asInt(json['chapter_order']),
      );

  int chapterId;
  String chapterName;
  int chapterOrder;

  @override
  String toString() {
    return jsonEncode(this);
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'chapter_id': chapterId,
        'chapter_name': chapterName,
        'chapter_order': chapterOrder,
      };
}
