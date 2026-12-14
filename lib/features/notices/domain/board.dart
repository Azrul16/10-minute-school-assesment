import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'notice.dart';
part 'board.g.dart';

@Riverpod(keepAlive: true)
NoticeRepository repository(Ref ref) => throw UnimplementedError();

@Riverpod(keepAlive: true)
class Board extends _$Board {
  final _pendingIds = <String>{};
  Future<void> _lastWrite = Future.value();
  bool get busy => _pendingIds.isNotEmpty;

  @override
  Future<List<Notice>> build() => ref.watch(repositoryProvider).fetch();

  Future<void> reload() async {
    if (busy || state.isLoading) return;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => ref.read(repositoryProvider).fetch());
  }

  Future<bool> markRead([String? id]) async {
    final rows = state.asData?.value;
    if (rows == null || (id == null && busy)) return true;
    final ids = {
      for (final notice in rows)
        if (!notice.read && (id == null || id == notice.id)) notice.id,
    };
    if (ids.isEmpty) return true;
    _pendingIds.addAll(ids);
    void update(bool read) {
      state = AsyncData([
        for (final notice in state.requireValue)
          if (ids.contains(notice.id)) notice.copyWith(read: read) else notice,
      ]);
    }

    update(true);
    // Serialize persistence, but show each optimistic change immediately.
    final repository = ref.read(repositoryProvider);
    final save = _lastWrite.then((_) => repository.markRead(id));
    _lastWrite = save.catchError((Object _) {});
    try {
      await save;
      return true;
    } catch (_) {
      if (ref.mounted) update(false);
      return false;
    } finally {
      _pendingIds.removeAll(ids);
      if (ref.mounted && !busy) state = AsyncData([...state.requireValue]);
    }
  }
}
