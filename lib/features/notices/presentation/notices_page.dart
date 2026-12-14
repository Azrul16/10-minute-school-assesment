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
  String? expandedId;
  Board get board => ref.read(boardProvider.notifier);

  Future<void> _markRead([String? id]) async {
    final saved = await board.markRead(id);
    if (!mounted || saved) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.tr('failed')),
        action: SnackBarAction(
          label: context.tr('retry'),
          onPressed: () => _markRead(id),
        ),
      ),
    );
  }

  Future<void> _reload() async {
    if (board.busy) return;
    setState(() => expandedId = null);
    await board.reload();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(boardProvider);
    final rows = state.asData?.value ?? [];
    final count = rows.where((notice) => !notice.read).length;
    final colors = Theme.of(context).colorScheme;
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
                  backgroundColor: colors.primary,
                  textColor: colors.onPrimary,
                  label: Text('$count'),
                ),
              ),
            ],
          ],
        ),
        actions: [
          if (rows.isNotEmpty)
            TextButton(
              onPressed: count == 0 || board.busy ? null : () => _markRead(),
              child: Text(context.tr('mark')),
            ),
          _settingsMenu(state.isLoading),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: state.when(
              loading: () => const Skeletons(),
              error: (_, _) => StatusView('error', retry: _reload),
              data: _buildFeed,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeed(List<Notice> rows) {
    // Keep an opened notice readable when its unread flag changes.
    final visible = rows
        .where(
          (notice) => switch (filter) {
            'all' => true,
            'unread' => !notice.read || expandedId == notice.id,
            _ => notice.category == filter,
          },
        )
        .toList();
    return RefreshIndicator(
      onRefresh: _reload,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          if (rows.isNotEmpty) SliverToBoxAdapter(child: _filters(context)),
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
                  final notice = visible[i];
                  final open = expandedId == notice.id;
                  return Padding(
                    key: ValueKey(notice.id),
                    padding: const EdgeInsets.only(bottom: Space.md),
                    child: NoticeCard(
                      notice: notice,
                      open: open,
                      onTap: () {
                        setState(() => expandedId = open ? null : notice.id);
                        if (!open && !notice.read) _markRead(notice.id);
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

  Widget _settingsMenu(bool loading) {
    bool checked(Option option) => option == Option.theme
        ? Theme.of(context).brightness == Brightness.dark
        : widget.enabled(option);
    return PopupMenuButton<Option>(
      tooltip: context.tr('options'),
      onSelected: (option) {
        if (option == Option.language) {
          context.setLocale(
            Locale(context.locale.languageCode == 'en' ? 'bn' : 'en'),
          );
          return;
        }
        widget.onOption(option, !checked(option));
        if (option == Option.simulate) _reload();
      },
      itemBuilder: (_) => [
        for (final option in Option.values)
          CheckedPopupMenuItem(
            value: option,
            enabled: option != Option.simulate || (!loading && !board.busy),
            checked: checked(option),
            child: Text(context.tr(option.name)),
          ),
      ],
    );
  }

  Widget _filters(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.sm),
      child: Wrap(
        spacing: Space.sm,
        children: [
          for (final key in ['all', 'unread', 'exams', 'classes', 'general'])
            ChoiceChip(
              shape: const StadiumBorder(),
              showCheckmark: false,
              selectedColor: colors.primary,
              side: BorderSide(
                color: key == filter ? colors.primary : colors.outlineVariant,
              ),
              label: Text(context.tr(key)),
              labelStyle: TextStyle(
                color: key == filter
                    ? colors.onPrimary
                    : colors.onSurfaceVariant,
              ),
              selected: filter == key,
              onSelected: (_) => setState(() {
                filter = key;
                expandedId = null;
              }),
            ),
        ],
      ),
    );
  }
}
