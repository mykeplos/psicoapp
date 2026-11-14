import 'package:material_ui/material_ui.dart';

import '../../core/widgets/coming_soon.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ComingSoon(
      title: 'Hola 👋',
      icon: Icons.home_rounded,
      message: 'Aquí verás tu racha, tu avance y la próxima clase.',
      stage: 'Etapa 3 · Progreso',
    );
  }
}
