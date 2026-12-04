import 'dart:convert';

import 'package:get/get.dart';
import 'package:zai_x/models/json_utils.dart';

class ComicViewPointModel {
  ComicViewPointModel({
    required this.id,
    required this.uid,
    required this.content,
    required this.num,
    required this.page,
  });

  factory ComicViewPointModel.fromJson(List<dynamic> json) {
    int intAt(int idx) => idx < json.length ? asInt(json[idx]) : 0;
    String strAt(int idx) => idx < json.length ? asString(json[idx]) : '';
    return ComicViewPointModel(
      id: intAt(0),
      num: intAt(1).obs,
      page: intAt(5),
      uid: intAt(6),
      content: strAt(7),
    );
  }

  int id;
  int uid;
  String content;
  RxInt num;
  int page;

  @override
  String toString() {
    return jsonEncode(this);
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'uid': uid,
        'content': content,
        'num': num.value,
        'page': page,
      };
}
