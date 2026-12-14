import 'package:assesment/features/notices/domain/board.dart';
import 'package:assesment/features/notices/domain/notice.dart';
import 'package:assesment/features/notices/presentation/notice_card.dart';
import 'package:assesment/features/notices/presentation/notices_page.dart';
import 'package:assesment/features/notices/presentation/states.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EmptyRepository implements NoticeRepository {
  @override
  Future<List<Notice>> fetch({bool unreadOnly = false}) async {
    await Future<void>.delayed(const Duration(seconds: 5));
    return [];
  }

  @override
  Future<void> markRead(String? id) => throw UnimplementedError();
}

class Strings extends AssetLoader {
  @override
  Future<Map<String, dynamic>> load(String path, Locale locale) async => {
    'notices': 'Notices',
    'options': 'Settings',
    'empty': 'No notices yet',
    'hint': 'No results',
    'classes': 'ক্লাস',
  };
}

void main() {
  testWidgets('skeletons remain until the delayed empty response', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('en')],
        path: 'test',
        assetLoader: Strings(),
        child: ProviderScope(
          overrides: [repositoryProvider.overrideWithValue(EmptyRepository())],
          child: Builder(
            builder: (context) => MaterialApp(
              locale: context.locale,
              localizationsDelegates: [
                ...GlobalMaterialLocalizations.delegates,
                ...context.localizationDelegates,
              ],
              supportedLocales: context.supportedLocales,
              home: NoticesPage(onOption: (_, _) {}, enabled: (_) => false),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(Skeletons), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 4700));
    expect(find.byType(Skeletons), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('No notices yet'), findsOneWidget);
  });

  testWidgets('Bangla applies to both the card title and expanded body', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    const notice = Notice(
      id: '1',
      category: 'classes',
      time: '09:00:00',
      titleEn: 'Class',
      titleBn: 'গণিত ক্লাস',
      bodyEn: 'Tomorrow',
      bodyBn: 'আগামীকাল',
      read: true,
    );
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('bn')],
        startLocale: const Locale('bn'),
        path: 'test',
        assetLoader: Strings(),
        child: Builder(
          builder: (context) => MaterialApp(
            locale: context.locale,
            localizationsDelegates: [
              ...GlobalMaterialLocalizations.delegates,
              ...context.localizationDelegates,
            ],
            supportedLocales: context.supportedLocales,
            home: Scaffold(
              body: NoticeCard(notice: notice, open: true, onTap: () {}),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(notice.titleBn), findsOneWidget);
    expect(find.text(notice.bodyBn), findsOneWidget);
  });
}
