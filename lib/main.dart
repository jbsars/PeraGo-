import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'state/app_store.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final store = AppStore();
  runApp(
    ChangeNotifierProvider<AppStore>.value(
      value: store,
      child: const PeraGoApp(),
    ),
  );
  store.init();
}
