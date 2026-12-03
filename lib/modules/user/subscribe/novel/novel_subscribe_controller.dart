import 'package:zai_x/app/app_constant.dart';
import 'package:zai_x/app/controller/base_controller.dart';
import 'package:zai_x/models/user/subscribe_novel_model.dart';
import 'package:zai_x/requests/user_request.dart';
import 'package:zai_x/services/user_service.dart';
import 'package:zai_x/services/app_settings_service.dart';
import 'package:get/get.dart';
import 'package:zai_x/app/i18n.dart';

class NovelSubscribeController
    extends BasePageController<UserSubscribeNovelModel> {
  NovelSubscribeController() {
    for (var item in List.generate(
        26, (index) => String.fromCharCode(index + 65).toLowerCase())) {
      letters.addAll({item: "${item.toUpperCase()}开头".ui});
    }
  }
  final UserRequest request = UserRequest();

  var letter = "".obs;

  Map letters = {
    "": "全部".ui,
    "number": "数字开头".ui,
  };

  Map<int, String> types = {
    0: "全部订阅".ui,
    2: "已读".ui,
    1: "未读".ui,
  };
  var type = 0.obs;

  /// 排序方式
  /// * [0] 订阅时间（接口默认顺序，新到旧）
  /// * [1] 订阅时间（旧到新）
  /// * [2] 更新时间（新到旧）
  /// * [3] 更新时间（旧到新）
  Map<int, String> sorts = {
    0: "订阅时间 ↓".ui,
    1: "订阅时间 ↑".ui,
    2: "更新时间 ↓".ui,
    3: "更新时间 ↑".ui,
  };
  late var sort = AppSettingsService.instance.subscribeSort.value.obs;

  void setSort(int value) {
    if (sort.value == value) {
      return;
    }
    sort.value = value;
    AppSettingsService.instance.setSubscribeSort(value);
    refreshData();
  }

  @override
  Future loadData({bool showPageLoading = true}) async {
    await super.loadData(showPageLoading: showPageLoading);
    if (sort.value == 0) {
      return;
    }
    var guard = 0;
    while (canLoadMore.value && list.length < 500 && guard++ < 25) {
      await super.loadData();
    }
    canLoadMore.value = false;
    applySort();
  }

  void applySort() {
    switch (sort.value) {
      case 1:
        // 介面預設是新到舊，反轉即為舊到新
        list.value = list.reversed.toList();
        return;
      case 2:
        list.sort(
          (a, b) => (b.lastUpdateChapterId ?? 0)
              .compareTo(a.lastUpdateChapterId ?? 0),
        );
        break;
      case 3:
        list.sort(
          (a, b) => (a.lastUpdateChapterId ?? 0)
              .compareTo(b.lastUpdateChapterId ?? 0),
        );
        break;
      default:
        return;
    }
    list.refresh();
  }

  @override
  Future<List<UserSubscribeNovelModel>> getData(int page, int pageSize) async {
    var ls = await request.novelSubscribes(
      subType: type.value,
      letter: letter.value,
      page: page - 1,
    );
    UserService.instance.subscribedNovelIds.addAll(ls.map((e) => e.id));
    return ls;
  }

  var editMode = false.obs;
  void cancelEdit() {
    for (var item in list) {
      item.isChecked.value = false;
    }
    editMode.value = false;
  }

  void cancelSub() async {
    var ids = list.where((x) => x.isChecked.value).map((e) => e.id).toList();
    if (ids.isEmpty) {
      cancelEdit();
      return;
    }
    cancelEdit();
    await UserService.instance.cancelSubscribe(ids, AppConstant.kTypeNovel);
    easyRefreshController.callRefresh();
  }
}
