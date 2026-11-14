import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';

/// Pantalla provisoria para las pestañas que aún no se programan.
///
/// Muestra el título de la sección, un ícono y en qué etapa de la hoja de
/// ruta se va a construir.
class ComingSoon extends StatelessWidget {
  const ComingSoon({
    super.key,
    required this.title,
    required this.icon,
    required this.message,
    required this.stage,
  });

  final String title;
  final IconData icon;
  final String message;
  final String stage;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          Text(title, style: text.headlineSmall),
          const SizedBox(height: 40),
          Center(
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(color: c.soft, shape: BoxShape.circle),
              child: Icon(icon, size: 34, color: c.softInk),
            ),
          ),
          const SizedBox(height: 16),
          Text(message, textAlign: TextAlign.center, style: text.titleMedium),
          const SizedBox(height: 8),
          Text(
            'Se construye en la $stage.',
            textAlign: TextAlign.center,
            style: text.bodySmall,
          ),
        ],
      ),
    );
  }
}
