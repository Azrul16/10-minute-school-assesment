import 'package:freezed_annotation/freezed_annotation.dart';
part 'notice.freezed.dart';

@freezed
abstract class Notice with _$Notice {
  const factory Notice({
    required String id,
    required String category,
    required String time,
    required String titleEn,
    required String titleBn,
    required String bodyEn,
    required String bodyBn,
    required bool read,
  }) = _Notice;
}

abstract interface class NoticeRepository {
  Future<List<Notice>> fetch({bool unreadOnly = false});
  Future<void> markRead(String? id);
}
