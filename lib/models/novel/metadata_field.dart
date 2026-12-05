import 'package:zai_x/models/json_utils.dart';

class NovelMetadataField {
  const NovelMetadataField({
    required this.key,
    required this.label,
    required this.type,
    required this.value,
    this.unit,
  });

  factory NovelMetadataField.fromJson(Map<String, dynamic> json) {
    final rawValue = json['value'];
    final value = rawValue is List
        ? rawValue
            .map((item) => item?.toString() ?? '')
            .where((item) => item.isNotEmpty)
            .toList()
        : rawValue is String || rawValue is num
            ? rawValue
            : null;
    return NovelMetadataField(
      key: asString(json['key']),
      label: asString(json['label']),
      type: asString(json['type'], defaultValue: 'text'),
      value: value,
      unit: asNullableString(json['unit']),
    );
  }

  final String key;
  final String label;
  final String type;
  final Object? value;
  final String? unit;

  Map<String, dynamic> toJson() => {
        'key': key,
        'label': label,
        'type': type,
        'value': value,
        if (unit != null) 'unit': unit,
      };
}

String novelMetadataSummary(List<NovelMetadataField> fields) {
  final values = <String>[];
  for (final field in fields) {
    if (values.length >= 2) break;
    if (field.type == 'long_text') continue;
    final raw = field.value;
    if (raw == null) continue;
    final value = raw is List ? raw.join('、') : raw.toString();
    if (value.trim().isEmpty) continue;
    values.add('${field.label}: $value${field.unit ?? ''}');
  }
  return values.join(' · ');
}
