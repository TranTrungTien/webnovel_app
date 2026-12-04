import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:zai_x/app/controller/base_controller.dart';
import 'package:zai_x/modules/user/login/user_login_controller.dart';
import 'package:zai_x/widgets/refresh_until_widget.dart';

class _TestPageController extends BasePageController<int> {
  @override
  Future<List<int>> getData(int page, int pageSize) async => [1, 2, 3];
}

void main() {
  group('Lifecycle & Widget Disposal Regression Suite', () {
    test('BasePageController.onClose disposes controllers idempotently', () {
      final ctrl = _TestPageController();
      expect(() => ctrl.onClose(), returnsNormally);
      expect(() => ctrl.onClose(), returnsNormally);
    });

    test('UserLoginController.onClose disposes text controllers cleanly', () {
      final ctrl = UserLoginController();
      ctrl.userNameController.text = 'user';
      ctrl.passwordController.text = 'secret';
      expect(() => ctrl.onClose(), returnsNormally);
    });

    testWidgets(
        'RefreshUntilWidget disposes AnimationController cleanly when unmounted mid-spin',
        (tester) async {
      await tester.pumpWidget(
        GetMaterialApp(
          home: Scaffold(
            body: RefreshUntilWidget(
              text: 'Refresh',
              onRefresh: () async {
                await Future<void>.delayed(const Duration(milliseconds: 200));
              },
            ),
          ),
        ),
      );

      await tester.tap(find.text('Refresh'));
      await tester.pump(const Duration(milliseconds: 50));

      // Unmount widget while 1s minimum spin timer is still active
      await tester
          .pumpWidget(const GetMaterialApp(home: Scaffold(body: SizedBox())));
      await tester.pump(const Duration(seconds: 1));
    });
  });
}
