import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'features/notices/data/mock_api.dart';
import 'features/notices/domain/board.dart';
import 'features/notices/presentation/notices_page.dart';
import 'features/notices/presentation/theme.dart';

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
        child: NoticeApp(api: api),
      ),
    ),
  );
}

class NoticeApp extends StatefulWidget {
  const NoticeApp({super.key, required this.api});
  final MockApi api;

  @override
  State<NoticeApp> createState() => _NoticeAppState();
}

class _NoticeAppState extends State<NoticeApp> {
  ThemeMode _mode = ThemeMode.system;

  bool _enabled(Option option) => switch (option) {
    Option.load => widget.api.failLoad,
    Option.save => widget.api.failSave,
    Option.simulate => widget.api.empty,
    Option.theme || Option.language => false,
  };

  void _setOption(Option option, bool value) {
    switch (option) {
      case Option.load:
        widget.api.failLoad = value;
      case Option.save:
        widget.api.failSave = value;
      case Option.simulate:
        widget.api.empty = value;
      case Option.theme:
        setState(() => _mode = value ? ThemeMode.dark : ThemeMode.light);
      case Option.language:
        break;
    }
  }

  late final _router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => NoticesPage(enabled: _enabled, onOption: _setOption),
      ),
    ],
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    theme: boardTheme(Brightness.light),
    darkTheme: boardTheme(Brightness.dark),
    themeMode: _mode,
    routerConfig: _router,
    debugShowCheckedModeBanner: false,
    locale: context.locale,
    supportedLocales: context.supportedLocales,
    localizationsDelegates: [
      ...GlobalMaterialLocalizations.delegates,
      ...context.localizationDelegates,
    ],
  );
}
