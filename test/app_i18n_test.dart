import 'package:flutter_test/flutter_test.dart';
import 'package:zai_x/app/i18n.dart';

void main() {
  tearDown(() => AppI18n.apply(AppI18n.english));

  test('English is the default and translates common interface text', () {
    expect(AppI18n.locale.languageCode, 'en');
    expect('漫画'.ui, 'Manga');
    expect('资讯'.ui, 'News');
    expect('轻小说'.ui, 'Light novels');
    expect('书架'.ui, 'Library');
    expect('画廊'.ui, 'Gallery');
    expect('我的'.ui, 'My account');
    expect('我的'.i18n, '我的');
    expect('连载中'.ui, 'Ongoing');
    expect('连载中'.i18n, '连载中');
    expect('3个'.ui, '3 items');
    expect('今天还能用 2 次。'.ui, '2 attempts remaining today.');
    expect('正在下载新版本'.ui, 'Downloading the update…');
    expect('校园恋爱，已完结'.ui, 'Completed school romance');
    expect(
      '已看过 2 / 10 话 · 长按可标记'.ui,
      'Read 2 / 10 chapters · Long press to mark',
    );
    expect('上次同步：10 minutes ago'.ui, 'Last synced: 10 minutes ago');
    expect(
      '上次成绩：60 分（已过关）'.ui,
      'Last score: 60 (Passed)',
    );
    expect(
      'AI 会领取一份新考卷，查询题目提到的作品资料后作答，并自动交卷。'.ui,
      'AI will get a new exam, look up titles mentioned in the questions, answer them, and submit automatically.',
    );
  });

  test('Vietnamese locale translates common interface text', () {
    AppI18n.apply(AppI18n.vietnamese);

    expect(AppI18n.locale.languageCode, 'vi');
    expect('漫画'.ui, 'Truyện tranh');
    expect('资讯'.ui, 'Tin tức');
    expect('轻小说'.ui, 'Light novel');
    expect('书架'.ui, 'Tủ sách');
    expect('画廊'.ui, 'Thư viện ảnh');
    expect('界面语言'.ui, 'Ngôn ngữ giao diện');
    expect('5天前'.ui, '5 ngày trước');
    expect('下载中(3)'.ui, 'Đang tải (3)');
    expect('校园恋爱，已完结'.ui, 'Truyện tình cảm học đường đã hoàn thành');
  });

  test('Chinese locales preserve simplified and traditional behavior', () {
    AppI18n.apply(AppI18n.simplifiedChinese);
    expect(AppI18n.locale.countryCode, 'CN');
    expect('热门连载'.ui, '热门连载');

    AppI18n.apply(AppI18n.traditionalChinese);
    expect(AppI18n.locale.countryCode, 'TW');
    expect('热门连载'.ui, '熱門連載');
    expect('漫画标题'.i18n, '漫畫標題');
  });

  test('interpolated interface messages retain values when translated', () {
    AppI18n.apply(AppI18n.english);
    expect('4天前'.ui, '4 days ago');
    expect('目录(12)'.ui, 'Chapters (12)');
    expect('正在阅读 3 部作品的简介…'.ui, 'Reading summaries for 3 titles…');
    expect('AI 正在作答 5 道题…'.ui, 'AI is answering 5 questions…');

    AppI18n.apply(AppI18n.vietnamese);
    expect('下载中(3)'.ui, 'Đang tải (3)');
    expect('正在阅读 3 部作品的简介…'.ui, 'Đang đọc giới thiệu của 3 truyện…');
  });
}
