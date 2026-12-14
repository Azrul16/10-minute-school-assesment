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
    final n = notice;
    final bn = context.locale.languageCode == 'bn';
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final icon = switch (n.category) {
      'classes' => Icons.videocam_outlined,
      'exams' => Icons.assignment_outlined,
      _ => Icons.campaign_outlined,
    };
    final time = TimeOfDay(
      hour: int.parse(n.time.substring(0, 2)),
      minute: int.parse(n.time.substring(3, 5)),
    ).format(context);
    final radius = BorderRadius.circular(Space.lg);
    return Semantics(
      expanded: open,
      child: Material(
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: open ? c.primary : c.outlineVariant),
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
                  Row(
                    children: [
                      Container(
                        width: Space.icon,
                        height: Space.icon,
                        decoration: BoxDecoration(
                          color: n.read
                              ? c.surfaceContainerLow
                              : c.primaryContainer,
                          borderRadius: BorderRadius.circular(Space.md),
                        ),
                        child: Icon(
                          icon,
                          color: n.read ? c.onSurfaceVariant : c.primary,
                        ),
                      ),
                      const SizedBox(width: Space.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              bn ? n.titleBn : n.titleEn,
                              style: theme.textTheme.titleMedium!.copyWith(
                                fontWeight: n.read
                                    ? FontWeight.w500
                                    : FontWeight.w700,
                                color: n.read && !open
                                    ? c.onSurfaceVariant
                                    : c.onSurface,
                              ),
                            ),
                            const SizedBox(height: Space.xs),
                            Text(
                              '$time  ·  ${context.tr(n.category)}',
                              style: theme.textTheme.bodySmall!.copyWith(
                                color: c.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: Space.sm),
                      if (!n.read)
                        Text(
                          context.tr('new'),
                          style: theme.textTheme.labelMedium!.copyWith(
                            color: c.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        )
                      else
                        Icon(
                          open ? Icons.expand_less : Icons.expand_more,
                          color: c.onSurfaceVariant,
                        ),
                    ],
                  ),
                  if (open) ...[
                    const Divider(height: Space.xl),
                    Text(
                      bn ? n.bodyBn : n.bodyEn,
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
}
