import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'core/content/content.dart';
import 'features/profile/settings.dart';
import 'features/progress/progress.dart';
import 'features/progress/progress_store.dart';
import 'features/schedule/career.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final (content, progress, career, settings) = await (
    Content.load(rootBundle),
    Progress.load(DeviceProgressStore()),
    Career.load(DeviceProgressStore(storageKey: careerStorageKey)),
    Settings.load(DeviceProgressStore(storageKey: settingsStorageKey)),
  ).wait;
  runApp(
    PsicoApp(
      content: content,
      progress: progress,
      career: career,
      settings: settings,
    ),
  );
}
