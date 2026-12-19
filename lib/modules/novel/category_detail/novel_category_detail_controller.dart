import 'package:zai_x/app/controller/base_controller.dart';
import 'package:zai_x/models/novel/category_filter_model.dart';
import 'package:zai_x/models/novel/category_novel_model.dart';
import 'package:zai_x/requests/novel_request.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:zai_x/app/i18n.dart';

class NovelCategoryDetailController
    extends BasePageController<NovelCategoryNovelModel> {
  final int id;
  NovelCategoryDetailController(this.id);
  final NovelRequest request = NovelRequest();
  RxList<NovelCategoryFilterModel> filters = RxList<NovelCategoryFilterModel>();
  NovelCategoryFilterModel? _genreFilter;

  @override
  void onInit() {
    loadFilter();
    super.onInit();
  }

  String getTitle() {
    var items =
        filters.where((x) => x.selectId.value != 0 && x.title != "排序".ui);

    if (items.isEmpty) {
      return "全部小说".ui;
    } else {
      return items
          .map((e) =>
              e.items.firstWhere((x) => x.tagId == e.selectId.value).tagName)
          .join("-");
    }
  }

  void loadFilter() async {
    try {
      final genreGroups = await request.categoryFilter();
      _genreFilter = genreGroups.isNotEmpty ? genreGroups.first : null;
      filters.value = genreGroups;
      for (var item in filters) {
        var tag = item.items.firstWhereOrNull((x) => x.tagId == id);
        if (tag != null) {
          item.selectId.value = tag.tagId;
        }
      }
      filters.insert(
        0,
        NovelCategoryFilterModel(
          title: "排序".ui,
          items: [
            NovelCategoryFilterItemModel(tagId: 1, tagName: "更新排序".ui),
            NovelCategoryFilterItemModel(tagId: 2, tagName: "热度排序".ui),
          ],
        )..selectId.value = 1,
      );
      filters.insert(
        1,
        NovelCategoryFilterModel(
          title: "状态".ui,
          items: [
            NovelCategoryFilterItemModel(tagId: 0, tagName: "全部".ui),
            NovelCategoryFilterItemModel(tagId: 1, tagName: "连载中".ui),
            NovelCategoryFilterItemModel(tagId: 2, tagName: "已完结".ui),
          ],
        ),
      );
    } catch (e) {
      SmartDialog.showToast(e.toString());
    }
  }

  @override
  Future<List<NovelCategoryNovelModel>> getData(int page, int pageSize) async {
    if (filters.isEmpty) {
      return await request.categoryNovel(cateId: id, page: page - 1);
    } else {
      var sort = filters.first.selectId.value;
      var status = filters[1].selectId.value;
      var cateId = _genreFilter?.selectId.value ?? 0;

      return await request.categoryNovel(
          cateId: cateId, status: status, sort: sort, page: page - 1);
    }
  }
}
