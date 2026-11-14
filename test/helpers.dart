import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:psicoapp/app/app.dart';
import 'package:psicoapp/core/content/content.dart';
import 'package:psicoapp/features/progress/progress.dart';

Content? _cached;

/// Contenido real ya cargado (después de llamar a [pumpPsicoApp]).
Content get testContent => _cached!;

/// Carga el contenido real (una sola vez) y muestra la app.
Future<Progress> pumpPsicoApp(WidgetTester tester) async {
  _cached ??= await tester.runAsync(() => Content.load(rootBundle));
  final progress = Progress();
  await tester.pumpWidget(PsicoApp(content: _cached!, progress: progress));
  await tester.pumpAndSettle();
  return progress;
}
