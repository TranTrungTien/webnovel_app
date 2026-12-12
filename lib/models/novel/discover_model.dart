import 'package:zai_x/models/json_utils.dart';
import 'package:zai_x/models/novel/latest_model.dart';

class DiscoverSortOptionModel {
  const DiscoverSortOptionModel({required this.id, required this.label});

  factory DiscoverSortOptionModel.fromJson(Map<String, dynamic> json) =>
      DiscoverSortOptionModel(
        id: asString(json['id']),
        label: asString(json['label']),
      );

  final String id;
  final String label;
}

class DiscoverChannelOptionModel {
  const DiscoverChannelOptionModel({
    required this.id,
    required this.label,
    required this.sorts,
    required this.defaultSort,
  });

  factory DiscoverChannelOptionModel.fromJson(Map<String, dynamic> json) =>
      DiscoverChannelOptionModel(
        id: asString(json['id']),
        label: asString(json['label']),
        sorts: asJsonList(json['sorts'])
            .whereType<Map>()
            .map((item) => DiscoverSortOptionModel.fromJson(asJsonMap(item)))
            .toList(),
        defaultSort: asString(json['defaultSort']),
      );

  final String id;
  final String label;
  final List<DiscoverSortOptionModel> sorts;
  final String defaultSort;
}

class DiscoverCapabilitiesModel {
  const DiscoverCapabilitiesModel({
    required this.channels,
    required this.defaultChannel,
  });

  factory DiscoverCapabilitiesModel.fromJson(Map<String, dynamic> json) =>
      DiscoverCapabilitiesModel(
        channels: asJsonList(json['channels'])
            .whereType<Map>()
            .map((item) => DiscoverChannelOptionModel.fromJson(asJsonMap(item)))
            .toList(),
        defaultChannel: asString(json['defaultChannel']),
      );

  final List<DiscoverChannelOptionModel> channels;
  final String defaultChannel;
}

class NovelDiscoverResponseModel {
  const NovelDiscoverResponseModel({
    required this.novels,
    required this.capabilities,
    required this.channel,
    required this.sort,
    required this.hasMore,
  });

  factory NovelDiscoverResponseModel.fromJson(Map<String, dynamic> json) =>
      NovelDiscoverResponseModel(
        novels: asJsonList(json['novelList'])
            .whereType<Map>()
            .map((item) => NovelLatestModel.fromJson(asJsonMap(item)))
            .toList(),
        capabilities: DiscoverCapabilitiesModel.fromJson(
          asJsonMap(json['capabilities']),
        ),
        channel: asString(json['channel']),
        sort: asString(json['sort']),
        hasMore: asBool(asJsonMap(json['pagination'])['has_more']),
      );

  final List<NovelLatestModel> novels;
  final DiscoverCapabilitiesModel capabilities;
  final String channel;
  final String sort;
  final bool hasMore;
}
