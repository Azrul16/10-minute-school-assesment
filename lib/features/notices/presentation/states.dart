import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import 'theme.dart';

class Skeletons extends StatelessWidget {
  const Skeletons({super.key});
  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHighest;
    Widget block(double height, [double? width]) => Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(Space.sm),
      ),
    );
    return ListView(
      padding: const EdgeInsets.all(Space.lg),
      children: [
        for (int i = 0; i < 7; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: Space.xl),
            child: Row(
              children: [
                block(Space.icon, Space.icon),
                const SizedBox(width: Space.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      block(Space.md),
                      const SizedBox(height: Space.sm),
                      FractionallySizedBox(
                        widthFactor: 0.55,
                        child: block(Space.sm),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class StatusView extends StatelessWidget {
  const StatusView(this.title, {super.key, this.retry});
  final String title;
  final VoidCallback? retry;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final error = retry != null;
    final caught = title == 'caught';
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Space.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: Space.icon,
              backgroundColor: error ? c.errorContainer : c.primaryContainer,
              child: Icon(
                error
                    ? Icons.warning_amber_rounded
                    : caught
                    ? Icons.done_all
                    : Icons.campaign_outlined,
                size: Space.icon,
                color: error ? c.onErrorContainer : c.primary,
              ),
            ),
            const SizedBox(height: Space.lg),
            Text(
              context.tr(title),
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            if (!caught) ...[
              const SizedBox(height: Space.sm),
              Text(
                context.tr(error ? 'check' : 'hint'),
                style: theme.textTheme.bodyLarge!.copyWith(
                  color: c.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (error) ...[
              const SizedBox(height: Space.lg),
              FilledButton(onPressed: retry, child: Text(context.tr('retry'))),
            ],
          ],
        ),
      ),
    );
  }
}
