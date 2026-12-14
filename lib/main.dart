import 'features/notices/presentation/theme.dart';

import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'features/notices/data/mock_api.dart';
import 'features/notices/domain/board.dart';
import 'features/notices/presentation/notices_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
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

final api = MockApi();
final mode = ValueNotifier(ThemeMode.system);

class NoticeApp extends StatelessWidget {
  const NoticeApp({super.key});
  static final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => NoticesPage(
          enabled: (o) => switch (o) {
            Option.load => api.failLoad,
            Option.save => api.failSave,
            Option.simulate => api.empty,
            Option.theme => mode.value == ThemeMode.dark,
            _ => false,
          },
          onOption: (o, value) {
            switch (o) {
              case Option.load:
                api.failLoad = value;
              case Option.save:
                api.failSave = value;
              case Option.simulate:
                api.empty = value;
              case Option.theme:
                mode.value = value ? ThemeMode.dark : ThemeMode.light;
              case Option.language:
                break;
            }
          },
        ),
      ),
    ],
  );
  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: mode,
    builder: (context, value, _) => MaterialApp.router(
      theme: boardTheme(Brightness.light),
      darkTheme: boardTheme(Brightness.dark),
      themeMode: value,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
      locale: context.locale,
      supportedLocales: context.supportedLocales,
      localizationsDelegates: context.localizationDelegates,
    ),
  );
}
