import 'package:material_ui/material_ui.dart';

import 'content.dart';

/// Hace disponible el [Content] para todas las pantallas.
///
/// Uso: `final content = ContentScope.of(context);`
class ContentScope extends InheritedWidget {
  const ContentScope({super.key, required this.content, required super.child});

  final Content content;

  static Content of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ContentScope>();
    assert(scope != null, 'No hay un ContentScope sobre este widget.');
    return scope!.content;
  }

  @override
  bool updateShouldNotify(ContentScope oldWidget) =>
      content != oldWidget.content;
}
