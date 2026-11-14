import 'dart:convert';

import 'package:flutter/services.dart';

import 'models.dart';

/// Todo el contenido de la app, cargado desde assets/data/.
///
/// Se carga una sola vez al abrir la app ([Content.load]) y después se
/// consulta con los métodos de búsqueda por id.
class Content {
  Content({
    required this.categories,
    required this.levels,
    required this.modules,
    required this.references,
    required this.authors,
    required this.schools,
    required this.quizzes,
    required this.practice,
  }) : _categories = {for (final c in categories) c.id: c},
       _levels = {for (final l in levels) l.id: l},
       _modules = {for (final m in modules) m.id: m},
       _authors = {for (final a in authors) a.id: a},
       _schools = {for (final s in schools) s.id: s};

  final List<ModuleCategory> categories;
  final List<Level> levels;
  final List<Module> modules;
  final Map<String, Reference> references;
  final List<Author> authors;
  final List<School> schools;
  final Map<String, List<Question>> quizzes;
  final Map<String, AreaPractice> practice;

  final Map<String, ModuleCategory> _categories;
  final Map<String, Level> _levels;
  final Map<String, Module> _modules;
  final Map<String, Author> _authors;
  final Map<String, School> _schools;

  ModuleCategory category(String id) => _lookup(_categories, id, 'categoría');
  Level level(String id) => _lookup(_levels, id, 'nivel');
  Module module(String id) => _lookup(_modules, id, 'módulo');
  Author author(String id) => _lookup(_authors, id, 'autor');
  School school(String id) => _lookup(_schools, id, 'escuela');
  Reference reference(String id) => _lookup(references, id, 'referencia');
  List<Question> quizFor(String moduleId) => quizzes[moduleId] ?? const [];

  static T _lookup<T>(Map<String, T> map, String id, String what) =>
      map[id] ?? (throw ArgumentError.value(id, 'id', 'No existe el/la $what'));

  /// Lee y convierte todos los archivos de assets/data/.
  static Future<Content> load(AssetBundle bundle) async {
    Future<dynamic> read(String name) async =>
        jsonDecode(await bundle.loadString('assets/data/$name'));

    final results = await Future.wait([
      read('categories.json'),
      read('modules.json'),
      read('references.json'),
      read('authors.json'),
      read('schools.json'),
      read('quizzes.json'),
      read('practice.json'),
    ]);
    final [cats, mods, refs, auths, schs, quiz, prac] = results;

    return Content(
      categories: [
        for (final c in (cats as Json)['categories'] as List<dynamic>)
          ModuleCategory.fromJson(c as Json),
      ],
      levels: [
        for (final l in cats['levels'] as List<dynamic>)
          Level.fromJson(l as Json),
      ],
      modules: [
        for (final m in mods as List<dynamic>) Module.fromJson(m as Json),
      ],
      references: {
        for (final e in (refs as Json).entries)
          e.key: Reference.fromJson(e.key, e.value as Json),
      },
      authors: [
        for (final a in auths as List<dynamic>) Author.fromJson(a as Json),
      ],
      schools: [
        for (final s in schs as List<dynamic>) School.fromJson(s as Json),
      ],
      quizzes: {
        for (final e in (quiz as Json).entries)
          e.key: [
            for (final q in e.value as List<dynamic>)
              Question.fromJson(q as Json),
          ],
      },
      practice: {
        for (final e in (prac as Json).entries)
          e.key: AreaPractice.fromJson(e.value as Json),
      },
    );
  }
}
