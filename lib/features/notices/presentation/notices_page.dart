import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/board.dart';
import '../domain/notice.dart';
import 'theme.dart';
import 'notice_card.dart';
import 'states.dart';

enum Option { language, theme, load, save, simulate }

class NoticesPage extends ConsumerStatefulWidget {
  const NoticesPage({super.key, required this.onOption, required this.enabled});
  final void Function(Option, bool) onOption;
  final bool Function(Option) enabled;
  @override
  ConsumerState<NoticesPage> createState() => _NoticesPageState();
}

class _NoticesPageState extends ConsumerState<NoticesPage> {
  String filter = 'all';
  String? expanded;
  Board get board => ref.read(boardProvider.notifier);

  Future<void> mark([String? id]) async {
    final ok = await board.mark(id);
    if (!mounted || ok) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.tr('failed')),
        action: SnackBarAction(
          label: context.tr('retry'),
          onPressed: () => mark(id),
        ),
      ),
    );
  }

  Future<void> reload() async {
    if (board.busy) return;
    setState(() => expanded = null);
    await board.reload();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(boardProvider);
    final rows = state.asData?.value ?? [];
    final count = rows.where((n) => !n.read).length;
    final c = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: Space.lg,
        title: Row(
          children: [
            Flexible(
              child: Text(
                context.tr('notices'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            if (rows.isNotEmpty) ...[
              const SizedBox(width: Space.sm),
              Semantics(
                label: context.tr('count', args: ['$count']),
                excludeSemantics: true,
                child: Badge(
                  backgroundColor: c.primary,
                  textColor: c.onPrimary,
                  label: Text('$count'),
                ),
              ),
            ],
          ],
        ),
        actions: [
          if (rows.isNotEmpty)
            TextButton(
              onPressed: count == 0 || board.busy ? null : () => mark(),
              child: Text(context.tr('mark')),
            ),
          PopupMenuButton<Option>(
            tooltip: context.tr('options'),
            onSelected: (o) {
              if (o == Option.language) {
                context.setLocale(
                  Locale(context.locale.languageCode == 'en' ? 'bn' : 'en'),
                );
                return;
              }
              widget.onOption(
                o,
                o == Option.theme
                    ? Theme.of(context).brightness != Brightness.dark
                    : !widget.enabled(o),
              );
              if (o == Option.simulate) reload();
            },
            itemBuilder: (_) => [
              for (final o in Option.values)
                CheckedPopupMenuItem(
                  value: o,
                  enabled:
                      o != Option.simulate || (!state.isLoading && !board.busy),
                  checked: o == Option.theme
                      ? Theme.of(context).brightness == Brightness.dark
                      : widget.enabled(o),
                  child: Text(context.tr(o.name)),
                ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: state.when(
              loading: () => const Skeletons(),
              error: (_, _) => StatusView('error', retry: reload),
              data: feed,
            ),
          ),
        ),
      ),
    );
  }

  Widget feed(List<Notice> rows) {
    final c = Theme.of(context).colorScheme;
    final visible = rows
        .where(
          (n) => switch (filter) {
            'all' => true,
            'unread' => !n.read || expanded == n.id,
            _ => n.category == filter,
          },
        )
        .toList();
    return RefreshIndicator(
      onRefresh: reload,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          if (rows.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  Space.lg,
                  0,
                  Space.lg,
                  Space.sm,
                ),
                child: Wrap(
                  spacing: Space.sm,
                  children: [
                    for (final key in [
                      'all',
                      'unread',
                      'exams',
                      'classes',
                      'general',
                    ])
                      ChoiceChip(
                        shape: const StadiumBorder(),
                        showCheckmark: false,
                        selectedColor: c.primary,
                        side: BorderSide(
                          color: key == filter ? c.primary : c.outlineVariant,
                        ),
                        label: Text(context.tr(key)),
                        labelStyle: TextStyle(
                          color: key == filter
                              ? c.onPrimary
                              : c.onSurfaceVariant,
                        ),
                        selected: filter == key,
                        onSelected: (_) => setState(() {
                          filter = key;
                          expanded = null;
                        }),
                      ),
                  ],
                ),
              ),
            ),
          if (visible.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: StatusView(
                rows.isNotEmpty && filter == 'unread' ? 'caught' : 'empty',
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: Space.lg),
              sliver: SliverList.builder(
                itemCount: visible.length,
                itemBuilder: (_, i) {
                  final n = visible[i];
                  final open = expanded == n.id;
                  return Padding(
                    key: ValueKey(n.id),
                    padding: const EdgeInsets.only(bottom: Space.md),
                    child: NoticeCard(
                      notice: n,
                      open: open,
                      onTap: () {
                        setState(() => expanded = open ? null : n.id);
                        if (!open && !n.read) mark(n.id);
                      },
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
