import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'features/notices/data/mock_api.dart';
import 'features/notices/domain/board.dart';
import 'features/notices/presentation/notices_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  final api = MockApi();
  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('bn')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      child: ProviderScope(
        retry: (_, _) => null,
        overrides: [repositoryProvider.overrideWithValue(DioNotices(api))],
        child: const NoticeApp(),
      ),
    ),
  );
}

class NoticeApp extends StatelessWidget {
  const NoticeApp({super.key});
  static final router = GoRouter(
    routes: [GoRoute(path: '/', builder: (_, _) => const NoticesPage())],
  );
  @override
  Widget build(BuildContext context) => MaterialApp.router(
    routerConfig: router,
    debugShowCheckedModeBanner: false,
    locale: context.locale,
    supportedLocales: context.supportedLocales,
    localizationsDelegates: context.localizationDelegates,
  );
}
