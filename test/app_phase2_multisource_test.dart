import 'package:flutter_test/flutter_test.dart';
import 'package:zai_x/models/novel/metadata_field.dart';
import 'package:zai_x/modules/user/subscribe/novel/novel_subscribe_view.dart';
import 'package:zai_x/widgets/net_image.dart';

void main() {
  group('App Phase 2: Multi-Source Client Compatibility', () {
    test('proxy fallback supports arbitrary external source domains', () {
      const origin = 'https://api.webnovel.example';

      expect(
        NetImage.buildProxyFallbackUrl(
          'https://img.sourceb.example/covers/58123.jpg',
          serverOrigin: origin,
        ),
        'https://api.webnovel.example/api/proxy/image?url=https%3A%2F%2Fimg.sourceb.example%2Fcovers%2F58123.jpg',
      );
      expect(
        NetImage.buildProxyFallbackUrl(
          'https://api.webnovel.example/api/proxy/image?url=https%3A%2F%2Fcdn.cdnshu.com%2Fa.jpg',
          serverOrigin: origin,
        ),
        isNull,
      );
      expect(
        NetImage.buildProxyFallbackUrl(
          'https://images.zaimanhua.com/cover.jpg',
          serverOrigin: origin,
        ),
        isNull,
      );
      expect(
        NetImage.buildProxyFallbackUrl(
          'https://placehold.co/320x440',
          serverOrigin: origin,
        ),
        isNull,
      );
    });

    test('DMZJ Referer is scoped to DMZJ hosts and custom headers win', () {
      expect(
        NetImage.resolveHeaders('https://images.zaimanhua.com/a.jpg', null),
        const {'Referer': 'http://www.zaimanhua.com/'},
      );
      expect(
        NetImage.resolveHeaders('https://img.sourceb.example/a.jpg', null),
        isNull,
      );
      expect(
        NetImage.resolveHeaders(
          'https://img.sourceb.example/a.jpg',
          const {'Referer': 'https://sourceb.example/'},
        ),
        const {'Referer': 'https://sourceb.example/'},
      );
    });

    test('metadata helpers split source badge from the summary', () {
      const fields = [
        NovelMetadataField(
          key: 'source_site',
          label: 'Nguồn gốc',
          type: 'text',
          value: 'sourceB',
        ),
        NovelMetadataField(
          key: 'word_count',
          label: 'Số chữ',
          type: 'number',
          value: 120000,
          unit: ' chữ',
        ),
      ];

      expect(novelSourceSite(fields), 'sourceB');
      expect(
        novelMetadataSummaryExcludingSource(fields),
        'Số chữ: 120000 chữ',
      );
    });

    test('ongoing status supports Vietnamese, Chinese, and English', () {
      expect(NovelSubscribeView.isOngoingStatus('Đang đăng'), isTrue);
      expect(NovelSubscribeView.isOngoingStatus('连载中'), isTrue);
      expect(NovelSubscribeView.isOngoingStatus('ongoing'), isTrue);
      expect(NovelSubscribeView.isOngoingStatus('Đã hoàn thành'), isFalse);
      expect(NovelSubscribeView.isOngoingStatus(null), isFalse);
    });
  });
}
