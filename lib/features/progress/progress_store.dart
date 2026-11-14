import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

typedef Json = Map<String, dynamic>;

/// Dónde se guarda el progreso.
abstract interface class ProgressStore {
  Future<Json?> load();
  Future<void> save(Json data);
  Future<void> clear();
}

/// Guarda el progreso en el teléfono con `shared_preferences`.
///
/// Todo va en una sola clave como JSON. El número de versión permite
/// cambiar el formato en el futuro sin perder lo guardado.
class DeviceProgressStore implements ProgressStore {
  DeviceProgressStore({SharedPreferencesAsync? prefs, this.storageKey = key})
    : _prefs = prefs ?? SharedPreferencesAsync();

  /// Clave del progreso. Otros datos (como la carrera) usan otra clave.
  static const key = 'psicoapp.progress.v1';

  final String storageKey;

  final SharedPreferencesAsync _prefs;

  @override
  Future<Json?> load() async {
    final raw = await _prefs.getString(storageKey);
    if (raw == null) return null;
    try {
      return jsonDecode(raw) as Json;
    } on FormatException {
      // Si el archivo se dañó, se parte de cero en vez de cerrar la app.
      return null;
    }
  }

  @override
  Future<void> save(Json data) =>
      _prefs.setString(storageKey, jsonEncode(data));

  @override
  Future<void> clear() => _prefs.remove(storageKey);
}

/// Guarda en memoria (para pruebas).
class MemoryProgressStore implements ProgressStore {
  MemoryProgressStore([this.data]);

  Json? data;
  int saves = 0;

  @override
  Future<Json?> load() async => data;

  @override
  Future<void> save(Json data) async {
    // Copia profunda, igual que si pasara por el disco.
    this.data = jsonDecode(jsonEncode(data)) as Json;
    saves++;
  }

  @override
  Future<void> clear() async => data = null;
}
