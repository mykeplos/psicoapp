import 'package:material_ui/material_ui.dart';

import '../../core/widgets/coming_soon.dart';

class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ComingSoon(
      title: 'Horario',
      icon: Icons.calendar_month_rounded,
      message: 'Tu horario académico por día y por semana.',
      stage: 'Etapa 5 · Horario',
    );
  }
}
