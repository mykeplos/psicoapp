import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:psicoapp/app/app.dart';
import 'package:psicoapp/app/theme/app_theme.dart';
import 'package:psicoapp/core/content/content.dart';
import 'package:psicoapp/core/content/content_scope.dart';
import 'package:psicoapp/features/profile/settings.dart';
import 'package:psicoapp/features/progress/progress.dart';
import 'package:psicoapp/features/schedule/career.dart';

Content? _cached;

/// Contenido real ya cargado (después de llamar a [pumpPsicoApp]).
Content get testContent => _cached!;

/// Carga el contenido real (una sola vez) y muestra la app en una pantalla
/// del ancho de un teléfono. Por defecto es alta, para que entren varias
/// secciones sin tener que desplazar.
Future<Progress> pumpPsicoApp(
  WidgetTester tester, {
  Size size = const Size(393, 1500),
  Progress? progress,
  Career? career,
  Settings? settings,
}) async {
  tester.view
    ..physicalSize = size * 2.75
    ..devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);

  _cached ??= await tester.runAsync(() => Content.load(rootBundle));
  final p = progress ?? Progress();
  await tester.pumpWidget(
    PsicoApp(
      content: _cached!,
      progress: p,
      career: career ?? Career(),
      settings: settings ?? Settings(),
    ),
  );
  await tester.pumpAndSettle();
  return p;
}

/// Toca una pestaña del menú inferior.
Future<void> openTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
  );
  await tester.pumpAndSettle();
}

/// Envuelve [child] con el contenido, el progreso y el tema de la app,
/// para probar una pantalla suelta (llamar antes a [pumpPsicoApp]).
Widget wrapWithApp(Widget child, {Progress? progress, Career? career}) =>
    ContentScope(
      content: testContent,
      child: ProgressScope(
        progress: progress ?? Progress(),
        child: CareerScope(
          career: career ?? Career(),
          child: SettingsScope(
            settings: Settings(),
            child: MaterialApp(theme: AppTheme.light(), home: child),
          ),
        ),
      ),
    );
