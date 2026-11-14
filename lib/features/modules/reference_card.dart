import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../core/content/models.dart';
import '../../core/widgets/common.dart';

/// Tarjeta de una referencia bibliográfica con botón para copiarla en APA.
class ReferenceCard extends StatelessWidget {
  const ReferenceCard(this.reference, {super.key, this.compact = false});

  final Reference reference;

  /// Versión corta (sin la fuente), usada dentro de las lecciones.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 4, 14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text(
                  reference.title,
                  style: text.titleSmall?.copyWith(height: 1.35),
                ),
                Text(
                  '${reference.author} · ${reference.year}',
                  style: text.bodySmall,
                ),
                if (!compact)
                  Text(
                    reference.source,
                    style: text.bodySmall?.copyWith(
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                const SizedBox(height: 4),
                Tag(reference.kind),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Copiar referencia APA',
            icon: Icon(Icons.copy_rounded, size: 18, color: c.muted),
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: reference.apa));
              if (!context.mounted) return;
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  const SnackBar(content: Text('Referencia APA copiada')),
                );
            },
          ),
        ],
      ),
    );
  }
}
