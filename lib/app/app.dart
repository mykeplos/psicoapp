import 'package:material_ui/material_ui.dart';

import 'shell.dart';
import 'theme/app_theme.dart';

/// Raíz de la app: tema claro/oscuro y pantalla principal con menú inferior.
class PsicoApp extends StatelessWidget {
  const PsicoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PsicoAPP',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: const AppShell(),
    );
  }
}
