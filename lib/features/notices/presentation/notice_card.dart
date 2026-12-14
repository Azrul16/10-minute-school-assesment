import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/notice.dart';
import 'theme.dart';

class NoticeCard extends StatelessWidget {
  const NoticeCard({
    super.key,
    required this.notice,
    required this.open,
    required this.onTap,
  });
  final Notice notice;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isBangla = context.locale.languageCode == 'bn';
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final radius = BorderRadius.circular(Space.lg);
    return Semantics(
      expanded: open,
      child: Material(
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: open ? colors.primary : colors.outlineVariant,
          ),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: AnimatedSize(
            alignment: Alignment.topCenter,
            duration: const Duration(milliseconds: 180),
            child: Padding(
              padding: const EdgeInsets.all(Space.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _header(context, isBangla),
                  if (open) ...[
                    const Divider(height: Space.xl),
                    Text(
                      isBangla ? notice.bodyBn : notice.bodyEn,
                      style: theme.textTheme.bodyLarge,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context, bool isBangla) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final icon = switch (notice.category) {
      'classes' => Icons.videocam_outlined,
      'exams' => Icons.assignment_outlined,
      _ => Icons.campaign_outlined,
    };
    final time = TimeOfDay(
      hour: int.parse(notice.time.substring(0, 2)),
      minute: int.parse(notice.time.substring(3, 5)),
    ).format(context);
    return Row(
      children: [
        Container(
          width: Space.icon,
          height: Space.icon,
          decoration: BoxDecoration(
            color: notice.read
                ? colors.surfaceContainerLow
                : colors.primaryContainer,
            borderRadius: BorderRadius.circular(Space.md),
          ),
          child: Icon(
            icon,
            color: notice.read ? colors.onSurfaceVariant : colors.primary,
          ),
        ),
        const SizedBox(width: Space.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isBangla ? notice.titleBn : notice.titleEn,
                style: theme.textTheme.titleMedium!.copyWith(
                  fontWeight: notice.read ? FontWeight.w500 : FontWeight.w700,
                  color: notice.read && !open
                      ? colors.onSurfaceVariant
                      : colors.onSurface,
                ),
              ),
              const SizedBox(height: Space.xs),
              Text(
                '$time  ·  ${context.tr(notice.category)}',
                style: theme.textTheme.bodySmall!.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: Space.sm),
        if (!notice.read)
          Text(
            context.tr('new'),
            style: theme.textTheme.labelMedium!.copyWith(
              color: colors.primary,
              fontWeight: FontWeight.bold,
            ),
          )
        else
          Icon(
            open ? Icons.expand_less : Icons.expand_more,
            color: colors.onSurfaceVariant,
          ),
      ],
    );
  }
}
