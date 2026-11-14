import 'package:material_ui/material_ui.dart';

import '../../core/widgets/coming_soon.dart';

class AuthorsScreen extends StatelessWidget {
  const AuthorsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ComingSoon(
      title: 'Autores',
      icon: Icons.people_rounded,
      message: 'Fichas de autores y mapa de escuelas.',
      stage: 'Etapa 4 · Autores',
    );
  }
}
