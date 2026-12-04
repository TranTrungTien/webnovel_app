import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:zai_x/models/comic/category_comic_model.dart';
import 'package:zai_x/models/comic/chapter_info.dart';
import 'package:zai_x/models/comic/detail_info.dart';
import 'package:zai_x/models/comic/detail_model.dart';
import 'package:zai_x/models/comic/view_point_model.dart';
import 'package:zai_x/models/db/comic_download_info.dart';
import 'package:zai_x/models/db/download_status.dart';
import 'package:zai_x/models/novel/category_model.dart';
import 'package:zai_x/models/novel/detail_model.dart';
import 'package:zai_x/models/novel/latest_model.dart';
import 'package:zai_x/models/novel/recommend_model.dart';
import 'package:zai_x/models/user/subscribe_novel_model.dart';
import 'package:zai_x/models/version_model.dart';

void main() {
  group('Data Models Regression Suite', () {
    test('ComicViewPointModel safely parses short arrays and serializes RxInt',
        () {
      final short = ComicViewPointModel.fromJson([101, 5]);
      expect(short.id, 101);
      expect(short.num.value, 5);
      expect(short.content, '');

      final full =
          ComicViewPointModel.fromJson([102, 9, 0, 0, 0, 3, 777, 'Nice!']);
      expect(full.page, 3);
      expect(full.uid, 777);
      expect(full.content, 'Nice!');

      // Must not throw JsonUnsupportedObjectError on RxInt
      final encoded = jsonEncode(full);
      final decoded = jsonDecode(encoded) as Map<String, dynamic>;
      expect(decoded['num'], 9);
    });

    test('ComicDetailInfo handles null chapter titles and safe toString()', () {
      final raw = ComicDetailModel.fromJson({
        'data': {
          'id': 42,
          'title': 'Test Comic',
          'chapters': [
            {'title': null, 'data': []}
          ],
        },
        'readingRecord': {},
      });
      final info = ComicDetailInfo.fromV4(raw);
      expect(info.volumes.single.title, '');
      expect(() => info.toString(), returnsNormally);
    });

    test(
        'ComicChapterDetail.fromDownload uses item.savePath without service singleton',
        () {
      final dl = ComicDownloadInfo(
        addTime: DateTime(2026, 1, 1),
        chapterId: 10,
        chapterSort: 1,
        comicCover: '',
        comicId: 99,
        comicName: 'Demo',
        files: ['001.jpg', '002.jpg'],
        index: 1,
        savePath: '/tmp/comics/99_10',
        status: DownloadStatus.complete,
        taskId: '99_10',
        total: 2,
        volumeName: 'Vol 1',
        urls: const [],
        chapterName: 'Ch 1',
        isVip: false,
        isLongComic: false,
      );

      final detail = ComicChapterDetail.fromDownload(dl);
      expect(detail.isLocal, true);
      expect(detail.pageUrls.length, 2);
      expect(detail.pageUrls.first.endsWith('001.jpg'), true);
    });

    test('NovelRecommendModel does not truncate lists longer than 6 items', () {
      final items = List.generate(
        15,
        (i) => {'id': i + 1, 'title': 'Novel $i', 'cover': ''},
      );
      final model = NovelRecommendModel.fromJson({
        'category_id': 59,
        'title': 'New Picks',
        'sort': 1,
        'data': items,
      });
      expect(model.data.length, 15);
    });

    test('NovelDetailDataModel parses partial/null fields without crashing',
        () {
      final model = NovelDetailModel.fromJson({
        'data': {'novel_id': 7, 'name': 'Minimal Novel'},
        'readingRecord': {},
      });
      expect(model.data.novelId, 7);
      expect(model.data.name, 'Minimal Novel');
      expect(model.data.volumesOrEmpty, isEmpty);
    });

    test(
        'NovelCategoryModel, NovelLatestModel, VersionModel preserve fields on round-trip',
        () {
      final cat = NovelCategoryModel.fromJson(
          {'tagId': 12, 'title': 'Fantasy', 'cover': 'a.png'});
      final catRoundTrip = NovelCategoryModel.fromJson(cat.toJson());
      expect(catRoundTrip.tagId, 12);
      expect(catRoundTrip.title, 'Fantasy');

      final latest = NovelLatestModel.fromJson({
        'id': 5,
        'title': 'Latest',
        'synopsis': 'Full synopsis preserved',
      });
      expect(latest.toJson()['synopsis'], 'Full synopsis preserved');

      final ver = VersionModel.fromJson({
        'version': '2.6.2',
        'version_num': 20602,
        'version_desc': 'Fix',
        'download_url': 'https://example.com/app.zip',
        'sha256': 'abcdef123456',
        'size': 1024,
      });
      expect(ver.sha256, 'abcdef123456');
      expect(ver.size, 1024);
    });

    test(
        'UserSubscribeNovelModel computes updateSortKey preferring lastUpdateTime',
        () {
      final a = UserSubscribeNovelModel.fromJson({
        'id': 1,
        'title': 'A',
        'last_update_chapter_id': 999999,
        'last_update_time': 1000,
        'readingRecord': {},
      });
      final b = UserSubscribeNovelModel.fromJson({
        'id': 2,
        'title': 'B',
        'last_update_chapter_id': 100,
        'last_update_time': 2000,
        'readingRecord': {},
      });
      expect(b.updateSortKey > a.updateSortKey, true);
      expect(AuthorTagList(id: 1, tagName: 'Author').tagName, 'Author');
    });
  });
}

extension on NovelDetailDataModel {
  List<Volume> get volumesOrEmpty => volume;
}
