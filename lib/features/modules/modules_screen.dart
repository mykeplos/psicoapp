import 'package:material_ui/material_ui.dart';

import '../../core/widgets/coming_soon.dart';

class ModulesScreen extends StatelessWidget {
  const ModulesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ComingSoon(
      title: 'Módulos',
      icon: Icons.menu_book_rounded,
      message: 'Los 10 módulos con sus lecciones y quizzes.',
      stage: 'Etapa 1 · Contenido',
    );
  }
}
