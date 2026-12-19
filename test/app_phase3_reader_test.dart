import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zai_x/modules/novel/reader/novel_horizontal_reader.dart';
import 'package:zai_x/requests/novel_request.dart';

void main() {
  group('App Phase 3: Novel Reader SSE & Horizontal Stability', () {
    test('stream events parse translated titles and paragraphs', () {
      final titleEvent = NovelStreamEvent.tryParse(
        'title_translated',
        '{"chapterId":"c1","titleVi":"Chương 1: Khởi hành"}',
      );
      expect(titleEvent?.type, 'title_translated');
      expect(titleEvent?.titleVi, 'Chương 1: Khởi hành');

      final paraEvent = NovelStreamEvent.tryParse(
        'paragraph_translated',
        '{"seqIndex":3,"textVi":"Hắn khẽ gật đầu.","isHumanLocked":true}',
      );
      expect(paraEvent?.type, 'paragraph_translated');
      expect(paraEvent?.seqIndex, 3);
      expect(paraEvent?.textVi, 'Hắn khẽ gật đầu.');
      expect(paraEvent?.isHumanLocked, isTrue);
    });

    testWidgets(
      'horizontal reader keeps its page view when text appends in the same chapter',
      (tester) async {
        final pageController = PageController();
        addTearDown(pageController.dispose);

        Widget buildReader(String text, int chapterId) {
          return MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 400,
                height: 600,
                child: NovelHorizontalReader(
                  text,
                  chapterId: chapterId,
                  controller: pageController,
                  style: const TextStyle(fontSize: 16, height: 1.5),
                ),
              ),
            ),
          );
        }

        const firstChunk =
            '　　Đoạn thứ nhất của chương truyện đang được dịch trực tiếp.';
        await tester.pumpWidget(buildReader(firstChunk, 100001));
        for (var frame = 0;
            frame < 30 && find.byType(PageView).evaluate().isEmpty;
            frame++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 500)),
        );
        await tester.pump();
        expect(find.byType(PageView), findsOneWidget);

        const secondChunk =
            '$firstChunk\n\n　　Đoạn thứ hai vừa được AI dịch xong và nối tiếp ngay phía sau.';
        await tester.pumpWidget(buildReader(secondChunk, 100001));
        await tester.pump();

        // Keep the existing PageView mounted while the updated text is paginated.
        expect(find.byType(PageView), findsOneWidget);
      },
    );
  });
}
