import 'package:material_ui/material_ui.dart';

import '../progress/progress_store.dart';

/// Clave donde se guardan los ajustes en el teléfono.
const settingsStorageKey = 'psicoapp.settings.v1';

/// Ajustes de la persona: nombre y tema.
class Settings extends ChangeNotifier {
  Settings({ProgressStore? store}) : _store = store ?? MemoryProgressStore();

  static Future<Settings> load(ProgressStore store) async {
    final settings = Settings(store: store);
    final data = await store.load();
    if (data != null) {
      settings._name = data['name'] as String? ?? '';
      settings._themeMode = ThemeMode.values.firstWhere(
        (m) => m.name == data['themeMode'],
        orElse: () => ThemeMode.system,
      );
    }
    return settings;
  }

  final ProgressStore _store;
  String _name = '';
  ThemeMode _themeMode = ThemeMode.system;

  String get name => _name;
  ThemeMode get themeMode => _themeMode;

  /// Primer nombre, para el saludo ("Hola, Ana").
  String get firstName => _name.trim().split(RegExp(r'\s+')).first;

  /// Inicial para el avatar, o "?" si no hay nombre.
  String get initial =>
      _name.trim().isEmpty ? '?' : _name.trim()[0].toUpperCase();

  set name(String value) {
    _name = value.trim();
    notifyListeners();
  }

  set themeMode(ThemeMode value) {
    _themeMode = value;
    notifyListeners();
  }

  @override
  void notifyListeners() {
    super.notifyListeners();
    _store.save({'version': 1, 'name': _name, 'themeMode': _themeMode.name});
  }
}

/// Hace disponibles los [Settings] y redibuja quien los usa al cambiar.
class SettingsScope extends InheritedNotifier<Settings> {
  const SettingsScope({
    super.key,
    required Settings settings,
    required super.child,
  }) : super(notifier: settings);

  static Settings of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<SettingsScope>();
    assert(scope != null, 'No hay un SettingsScope sobre este widget.');
    return scope!.notifier!;
  }
}
