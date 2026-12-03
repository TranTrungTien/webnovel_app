import 'package:get/get.dart';
import 'package:zai_x/app/controller/base_controller.dart';
import 'package:zai_x/models/novel/latest_model.dart';
import 'package:zai_x/requests/novel_request.dart';

class NovelDiscoverController extends BasePageController<NovelLatestModel> {
  final NovelRequest request = NovelRequest();

  /// 'male' | 'female' | 'full'
  final channel = 'male'.obs;

  /// 0 = New Picks, 1 = Top Clicks, 2 = Completed Picks (used for male/female)
  final sort = 0.obs;

  void selectChannel(String value) {
    if (channel.value == value) return;
    channel.value = value;
    refreshData();
  }

  void selectSort(int value) {
    if (sort.value == value) return;
    sort.value = value;
    refreshData();
  }

  @override
  Future<List<NovelLatestModel>> getData(int page, int pageSize) async {
    return request.discover(
      channel: channel.value,
      sort: sort.value,
      page: page,
    );
  }
}
