import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'notice.dart';
part 'board.g.dart';

@Riverpod(keepAlive: true)
NoticeRepository repository(Ref ref) => throw UnimplementedError();

@Riverpod(keepAlive: true)
class Board extends _$Board {
  final _pending = <String>{};
  Future<void> _tail = Future.value();
  bool get busy => _pending.isNotEmpty;

  @override
  Future<List<Notice>> build() => ref.watch(repositoryProvider).fetch();

  Future<void> reload() async {
    if (busy || state.isLoading) return;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => ref.read(repositoryProvider).fetch());
  }

  Future<bool> mark([String? id]) async {
    final rows = state.asData?.value;
    if (rows == null || (id == null && busy)) return true;
    final ids = {
      for (final n in rows)
        if (!n.read && (id == null || id == n.id)) n.id,
    };
    if (ids.isEmpty) return true;
    _pending.addAll(ids);
    void update(bool read) {
      state = AsyncData([
        for (final n in state.requireValue)
          if (ids.contains(n.id)) n.copyWith(read: read) else n,
      ]);
    }

    update(true);
    // Serialize persistence, but show each optimistic change immediately.
    final repo = ref.read(repositoryProvider);
    final save = _tail.then((_) => repo.markRead(id));
    _tail = save.catchError((Object _) {});
    try {
      await save;
      return true;
    } catch (_) {
      if (ref.mounted) update(false);
      return false;
    } finally {
      _pending.removeAll(ids);
      if (ref.mounted && !busy) state = AsyncData([...state.requireValue]);
    }
  }
}
