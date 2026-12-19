import 'package:flutter_test/flutter_test.dart';
import 'package:zai_x/models/novel/recommend_model.dart';
import 'package:zai_x/requests/common/http_client.dart';

void main() {
  group('App Phase 1 Fixes', () {
    test('recommend items preserve source identity fields', () {
      final item = NovelRecommendItemModel.fromJson({
        'id': 58123,
        'obj_id': 58123,
        'novel_id': '665f00000000000000000001',
        'legacy_id': 58123,
        'data_origin': 'source',
        'title': 'Vân Thượng Tiên Đồ',
        'sub_title': 'Vong Ngữ',
        'cover': 'https://cdn.cdnshu.com/cover.jpg',
        'status': 'Đang đăng',
      });

      expect(item.id, 58123);
      expect(item.novelId, '665f00000000000000000001');
      expect(item.legacyId, 58123);
      expect(item.dataOrigin, 'source');
      expect(item.toJson()['novel_id'], '665f00000000000000000001');
    });

    test('bad responses retain auth, rate-limit, and plain-text details', () {
      var unauthorizedCalled = false;
      final err401 = HttpClient.errorFromBadResponse(
        401,
        {'errno': 99, 'errmsg': 'Vui lòng đăng nhập lại', 'data': null},
        onUnauthorized: () => unauthorizedCalled = true,
      );
      expect(unauthorizedCalled, isTrue);
      expect(err401.code, 99);
      expect(err401.message, 'Vui lòng đăng nhập lại');

      final err429 = HttpClient.errorFromBadResponse(
        429,
        {'error': 'rate_limit_exceeded', 'retry_after_seconds': 42},
      );
      expect(err429.code, 429);
      expect(err429.message, contains('42s'));

      final err503 = HttpClient.errorFromBadResponse(
        503,
        'Đang dịch chương, vui lòng tải lại sau vài giây.',
      );
      expect(err503.code, 503);
      expect(err503.message,
          'Đang dịch chương, vui lòng tải lại sau vài giây.');
    });
  });
}
