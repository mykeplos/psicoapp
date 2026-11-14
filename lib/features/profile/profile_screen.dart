import 'package:material_ui/material_ui.dart';

import '../../core/widgets/coming_soon.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ComingSoon(
      title: 'Perfil',
      icon: Icons.person_rounded,
      message: 'Tus datos, ajustes y modo oscuro.',
      stage: 'Etapa 6 · Perfil y búsqueda',
    );
  }
}
