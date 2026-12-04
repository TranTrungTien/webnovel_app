import 'dart:convert';

import 'package:zai_x/models/json_utils.dart';

class VersionModel {
  VersionModel({
    required this.version,
    required this.versionNum,
    required this.versionDesc,
    required this.downloadUrl,
    this.sha256 = '',
    this.size = 0,
  });

  factory VersionModel.fromJson(Map<String, dynamic> json) => VersionModel(
        version: asString(json['version']),
        versionNum: asInt(json['version_num']),
        versionDesc: asString(json['version_desc']),
        downloadUrl: asString(json['download_url']),
        sha256: asString(json['sha256']),
        size: asInt(json['size']),
      );

  String version;
  int versionNum;
  String versionDesc;
  String downloadUrl;
  String sha256;
  int size;

  @override
  String toString() {
    return jsonEncode(this);
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'version': version,
        'version_num': versionNum,
        'version_desc': versionDesc,
        'download_url': downloadUrl,
        'sha256': sha256,
        'size': size,
      };
}
