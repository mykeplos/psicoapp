import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'core/content/content.dart';
import 'features/progress/progress.dart';
import 'features/progress/progress_store.dart';
import 'features/schedule/career.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final (content, progress, career) = await (
    Content.load(rootBundle),
    Progress.load(DeviceProgressStore()),
    Career.load(DeviceProgressStore(storageKey: careerStorageKey)),
  ).wait;
  runApp(PsicoApp(content: content, progress: progress, career: career));
}
