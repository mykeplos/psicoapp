import 'package:material_ui/material_ui.dart';

import '../core/content/content.dart';
import '../core/content/content_scope.dart';
import '../features/profile/settings.dart';
import '../features/progress/progress.dart';
import '../features/schedule/career.dart';
import 'shell.dart';
import 'theme/app_theme.dart';

/// Raíz de la app: contenido, progreso, carrera, ajustes (nombre y tema) y
/// pantalla principal con menú inferior.
class PsicoApp extends StatelessWidget {
  const PsicoApp({
    super.key,
    required this.content,
    required this.progress,
    required this.career,
    required this.settings,
  });

  final Content content;
  final Progress progress;
  final Career career;
  final Settings settings;

  @override
  Widget build(BuildContext context) {
    return ContentScope(
      content: content,
      child: ProgressScope(
        progress: progress,
        child: CareerScope(
          career: career,
          child: SettingsScope(
            settings: settings,
            child: ListenableBuilder(
              listenable: settings,
              builder: (context, _) => MaterialApp(
                title: 'PsicoAPP',
                debugShowCheckedModeBanner: false,
                theme: AppTheme.light(),
                darkTheme: AppTheme.dark(),
                themeMode: settings.themeMode,
                home: const AppShell(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
