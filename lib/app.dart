import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'data/models/enums.dart';
import 'features/root_shell.dart';
import 'state/app_store.dart';

class PeraGoApp extends StatelessWidget {
  const PeraGoApp({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    ThemeMode mode;
    switch (store.data.settings.appearance) {
      case AppearanceMode.light:
        mode = ThemeMode.light;
        break;
      case AppearanceMode.dark:
        mode = ThemeMode.dark;
        break;
      case AppearanceMode.system:
        mode = ThemeMode.system;
        break;
    }
    return MaterialApp(
      title: 'PeraGo',
      debugShowCheckedModeBanner: false,
      themeMode: mode,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: store.ready
          ? const RootShell()
          : const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
    );
  }
}
