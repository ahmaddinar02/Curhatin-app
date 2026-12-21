import 'package:flutter/material.dart';

import 'core/admin_settings.dart';
import 'core/admin_theme.dart';
import 'pages/admin_login_page.dart';
import 'pages/admin_shell_page.dart';
import 'services/admin_store.dart';

void main() {
  runApp(const CurhatinAdminApp());
}

class CurhatinAdminApp extends StatefulWidget {
  final AdminStore? store;

  const CurhatinAdminApp({super.key, this.store});

  @override
  State<CurhatinAdminApp> createState() => _CurhatinAdminAppState();
}

class _CurhatinAdminAppState extends State<CurhatinAdminApp> {
  late final AdminStore _store;
  late final bool _ownsStore;
  final AdminSettings _settings = AdminSettings.instance;

  @override
  void initState() {
    super.initState();
    _ownsStore = widget.store == null;
    _store = widget.store ?? AdminStore();
  }

  @override
  void dispose() {
    if (_ownsStore) {
      _store.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([_settings, _store]),
      builder: (context, _) {
        return MaterialApp(
          title: 'Curhatin Admin',
          debugShowCheckedModeBanner: false,
          themeMode: _settings.themeMode,
          theme: AdminTheme.buildLight(),
          darkTheme: AdminTheme.buildDark(),
          home: _store.isAuthenticated
              ? AdminShellPage(store: _store)
              : AdminLoginPage(store: _store),
        );
      },
    );
  }
}
