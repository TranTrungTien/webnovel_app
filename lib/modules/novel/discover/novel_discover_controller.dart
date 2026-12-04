import 'package:get/get.dart';
import 'package:zai_x/app/controller/base_controller.dart';
import 'package:zai_x/models/novel/discover_model.dart';
import 'package:zai_x/models/novel/latest_model.dart';
import 'package:zai_x/requests/novel_request.dart';

class NovelDiscoverController extends BasePageController<NovelLatestModel> {
  final NovelRequest request = NovelRequest();

  /// Options come from the active origin's normalized Discover capabilities.
  final channelOptions = <DiscoverChannelOptionModel>[].obs;
  final sortOptions = <DiscoverSortOptionModel>[].obs;
  final channel = ''.obs;

  final sort = ''.obs;

  /// false = Detailed Card List, true = 2-Column Visual Grid
  final isGridMode = false.obs;

  void selectChannel(String value) {
    if (channel.value == value) return;
    channel.value = value;
    refreshData();
  }

  void selectSort(String value) {
    if (sort.value == value) return;
    sort.value = value;
    refreshData();
  }

  void toggleLayoutMode() {
    isGridMode.value = !isGridMode.value;
  }

  @override
  Future<List<NovelLatestModel>> getData(int page, int pageSize) async {
    final response = await request.discover(
      channel: channel.value.isEmpty ? null : channel.value,
      sort: sort.value.isEmpty ? null : sort.value,
      page: page,
    );
    channelOptions.assignAll(response.capabilities.channels);
    final appliedChannel = response.channel;
    if (appliedChannel.isNotEmpty) channel.value = appliedChannel;
    final selectedChannel = channelOptions.firstWhereOrNull(
      (option) => option.id == channel.value,
    );
    sortOptions.assignAll(selectedChannel?.sorts ?? const []);
    if (response.sort.isNotEmpty) sort.value = response.sort;
    return response.novels;
  }
}
