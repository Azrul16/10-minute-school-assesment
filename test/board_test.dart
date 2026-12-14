import 'package:assesment/features/notices/domain/board.dart';
import 'package:assesment/features/notices/domain/notice.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeRepository implements NoticeRepository {
  final calls = <String?>[];
  bool fail = true;
  @override
  Future<List<Notice>> fetch({bool unreadOnly = false}) async => [
    for (final id in ['a', 'b', 'c'])
      Notice(
        id: id,
        category: 'classes',
        time: '11:00:00',
        titleEn: id,
        titleBn: id,
        bodyEn: id,
        bodyBn: id,
        read: id == 'c',
      ),
  ];
  @override
  Future<void> markRead(String? id) async {
    calls.add(id);
    if (fail) {
      fail = false;
      throw Exception();
    }
  }
}

void main() {
  late FakeRepository fake;
  late ProviderContainer container;
  late Board board;
  List<bool> flags() =>
      container.read(boardProvider).requireValue.map((n) => n.read).toList();
  setUp(() async {
    fake = FakeRepository();
    container = ProviderContainer.test(
      overrides: [repositoryProvider.overrideWithValue(fake)],
    );
    await container.read(boardProvider.future);
    board = container.read(boardProvider.notifier);
  });
  test(
    'duplicate taps coalesce and a failed save preserves other edits',
    () async {
      final a = board.markRead('a');
      board.markRead('a');
      final b = board.markRead('b');
      expect(flags(), [true, true, true]);
      expect(await a, false);
      expect(await b, true);
      expect(flags(), [false, true, true]);
      expect(fake.calls, ['a', 'b']);
    },
  );
  test('bulk failure restores the exact snapshot and retry succeeds', () async {
    final save = board.markRead();
    expect(flags(), [true, true, true]);
    expect(await save, false);
    expect(flags(), [false, false, true]);
    expect(await board.markRead(), true);
    expect(flags(), [true, true, true]);
  });
}
