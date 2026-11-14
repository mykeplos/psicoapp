import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'core/content/content.dart';
import 'features/progress/progress.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final content = await Content.load(rootBundle);
  runApp(PsicoApp(content: content, progress: Progress()));
}
