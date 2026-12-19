import 'package:flutter/material.dart';
import 'package:zai_x/models/novel/metadata_field.dart';

/// Compact pill displaying the origin source code from backend metadata.
class NovelSourceBadge extends StatelessWidget {
  const NovelSourceBadge({
    required this.fields,
    this.compact = false,
    super.key,
  });

  final List<NovelMetadataField> fields;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final source = novelSourceSite(fields);
    if (source == null) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bg = isDark
        ? theme.colorScheme.secondary.withValues(alpha: 0.18)
        : theme.colorScheme.primary.withValues(alpha: 0.10);
    final fg = isDark ? theme.colorScheme.secondary : theme.colorScheme.primary;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 5 : 6,
        vertical: compact ? 1.5 : 2,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        source,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: compact ? 9.5 : 10.5,
          fontWeight: FontWeight.w600,
          color: fg,
          height: 1.1,
        ),
      ),
    );
  }
}
