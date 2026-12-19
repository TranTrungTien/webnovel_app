import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class _DisposableDummyController extends GetxController {
  bool closed = false;

  @override
  void onClose() {
    closed = true;
    super.onClose();
  }
}

class _ScopedPage extends StatefulWidget {
  const _ScopedPage({required this.onTagCreated});

  final void Function(String tag, _DisposableDummyController controller)
      onTagCreated;

  @override
  State<_ScopedPage> createState() => _ScopedPageState();
}

class _ScopedPageState extends State<_ScopedPage> {
  late final String _tag;
  late final _DisposableDummyController controller;

  @override
  void initState() {
    super.initState();
    _tag = 'scoped_${UniqueKey()}';
    controller = Get.put(_DisposableDummyController(), tag: _tag);
    widget.onTagCreated(_tag, controller);
  }

  @override
  void dispose() {
    if (Get.isRegistered<_DisposableDummyController>(tag: _tag)) {
      Get.delete<_DisposableDummyController>(tag: _tag);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

void main() {
  group('App Phase 4: Scoped GetX Controller Lifecycle', () {
    testWidgets(
      'disposing a scoped StatefulWidget deletes its tagged GetX controller',
      (tester) async {
        late String createdTag;
        late _DisposableDummyController createdController;

        await tester.pumpWidget(
          MaterialApp(
            home: _ScopedPage(
              onTagCreated: (tag, ctrl) {
                createdTag = tag;
                createdController = ctrl;
              },
            ),
          ),
        );

        expect(
          Get.isRegistered<_DisposableDummyController>(tag: createdTag),
          isTrue,
        );
        expect(createdController.closed, isFalse);

        await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));

        expect(
          Get.isRegistered<_DisposableDummyController>(tag: createdTag),
          isFalse,
        );
        expect(createdController.closed, isTrue);
      },
    );
  });
}
