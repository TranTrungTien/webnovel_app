import 'package:flutter_test/flutter_test.dart';
import 'package:zai_x/app/utils.dart';
import 'package:zai_x/models/comic/chapter_info.dart';
import 'package:zai_x/modules/comic/reader/continuous_chapters.dart';
import 'package:zai_x/modules/novel/reader/novel_horizontal_reader.dart';

void main() {
  group('Utils & Reader Pure Logic Regression Suite', () {
    test(
        'Utils.safeImageFileName strips query strings and illegal filename chars',
        () {
      expect(
        Utils.safeImageFileName(
            'https://example.com/api/proxy/image?url=http%3A%2F%2Fcdn%2F1.jpg'),
        'image.jpg',
      );
      expect(
        Utils.safeImageFileName(
            'https://cdn.example.com/covers/book_01.webp?v=2&size=large'),
        'book_01.webp',
      );
      expect(
        Utils.safeImageFileName('bad:name*with?chars.png'),
        'bad_name_with_chars.png',
      );
    });

    test(
        'NovelHorizontalReader.splitText paginates empty, CJK, and combining marks safely',
        () {
      final emptyPages = NovelHorizontalReader.splitText(
        ComputeParameter(
          content: '',
          fontSize: 16,
          width: 300,
          maxLine: 20,
          lineHeight: 1.5,
          chineseWidth: 16,
          englishWidth: 9,
          symbolWidth: 6,
          spaceWidth: 5,
        ),
      );
      expect(emptyPages, isEmpty);

      final textPages = NovelHorizontalReader.splitText(
        ComputeParameter(
          content:
              'Chương 1: Tiếng Việt có dấu kết hợp.\nĐoạn thứ hai dài hơn một chút để kiểm tra xuống dòng.',
          fontSize: 16,
          width: 180,
          maxLine: 3,
          lineHeight: 1.5,
          chineseWidth: 16,
          englishWidth: 9,
          symbolWidth: 6,
          spaceWidth: 5,
        ),
      );
      expect(textPages.length, greaterThanOrEqualTo(2));
      expect(textPages.expand((p) => p).join(), contains('Tiếng Việt'));
    });

    test(
        'ContinuousChapters maps flat list index to (segment, page) accurately',
        () {
      final seg0 = ReaderSegment(
        chapterIndex: 0,
        detail: ComicChapterDetail(
          chapterId: 1,
          comicId: 10,
          chapterOrder: 1,
          direction: 1,
          chapterTitle: 'Ch 1',
          pageUrls: ['p1', 'p2', 'p3'],
          picnum: 3,
          commentCount: 0,
        ),
      );
      final seg1 = ReaderSegment(
        chapterIndex: 1,
        detail: ComicChapterDetail(
          chapterId: 2,
          comicId: 10,
          chapterOrder: 2,
          direction: 1,
          chapterTitle: 'Ch 2',
          pageUrls: ['p4', 'p5'],
          picnum: 2,
          commentCount: 0,
        ),
      );
      final continuous = ContinuousChapters([seg0, seg1]);
      expect(continuous.itemCount, 5);
      expect(continuous.indexOf(1, 0), 3);

      final pos = continuous.resolve(4)!;
      expect(pos.segment, 1);
      expect(pos.page, 1);
      expect(continuous.resolve(99), isNull);
    });
  });
}
