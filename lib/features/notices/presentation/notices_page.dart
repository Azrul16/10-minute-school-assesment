import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/board.dart';

class NoticesPage extends ConsumerWidget {
  const NoticesPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bn = context.locale.languageCode == 'bn';
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('notices'))),
      body: ref
          .watch(boardProvider)
          .when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => Center(
              child: TextButton(
                onPressed: ref.read(boardProvider.notifier).reload,
                child: Text(context.tr('retry')),
              ),
            ),
            data: (rows) => ListView(
              children: [
                for (final n in rows)
                  ExpansionTile(
                    title: Text(bn ? n.titleBn : n.titleEn),
                    children: [Text(bn ? n.bodyBn : n.bodyEn)],
                  ),
              ],
            ),
          ),
    );
  }
}
