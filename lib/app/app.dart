import 'package:material_ui/material_ui.dart';

import '../core/content/content.dart';
import '../core/content/content_scope.dart';
import '../features/progress/progress.dart';
import '../features/schedule/career.dart';
import 'shell.dart';
import 'theme/app_theme.dart';

/// Raíz de la app: tema claro/oscuro, contenido, progreso y pantalla
/// principal con menú inferior.
class PsicoApp extends StatelessWidget {
  const PsicoApp({
    super.key,
    required this.content,
    required this.progress,
    required this.career,
  });

  final Content content;
  final Progress progress;
  final Career career;

  @override
  Widget build(BuildContext context) {
    return ContentScope(
      content: content,
      child: ProgressScope(
        progress: progress,
        child: CareerScope(
          career: career,
          child: MaterialApp(
            title: 'PsicoAPP',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: ThemeMode.system,
            home: const AppShell(),
          ),
        ),
      ),
    );
  }
}
