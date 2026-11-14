import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'core/content/content.dart';
import 'features/progress/progress.dart';
import 'features/progress/progress_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final (content, progress) = await (
    Content.load(rootBundle),
    Progress.load(DeviceProgressStore()),
  ).wait;
  runApp(PsicoApp(content: content, progress: progress));
}
