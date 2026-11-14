import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../progress/progress_store.dart';

/// Clave donde se guarda la carrera en el teléfono.
const careerStorageKey = 'psicoapp.career.v1';

/// Nombres de los días (1 = lunes ... 7 = domingo).
const dayNames = [
  '',
  'Lunes',
  'Martes',
  'Miércoles',
  'Jueves',
  'Viernes',
  'Sábado',
  'Domingo',
];
const dayShortNames = ['', 'Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];

/// "08:30" → 510 minutos.
int toMinutes(String hhmm) {
  final [h, m] = hhmm.split(':').map(int.parse).toList();
  return h * 60 + m;
}

/// 510 → "08:30".
String fromMinutes(int minutes) =>
    '${(minutes ~/ 60).toString().padLeft(2, '0')}:'
    '${(minutes % 60).toString().padLeft(2, '0')}';

/// 95 → "1 h 35 min".
String formatDuration(int minutes) {
  if (minutes < 60) return '$minutes min';
  final h = minutes ~/ 60, m = minutes % 60;
  return m == 0 ? '$h h' : '$h h $m min';
}

/// Módulo relacionado según palabras del nombre del ramo (como el
/// prototipo). Devuelve `null` si no se reconoce.
String? guessModule(String courseName) {
  const rules = [
    ('pb', r'psicopatolog|psiquiatr|salud mental'),
    ('ec', r'entrevista|cl[ií]nica|psicoterapia|psicodin'),
    ('tcc', r'cognitiv|conductual|tcc'),
    (
      'or',
      r'organizacional|laboral|trabajo|recursos humanos|gesti[oó]n de personas',
    ),
    ('fo', r'jur[ií]dica|forense|criminol|legal|penal'),
    (
      'ed',
      r'educaci|educativ|aprendizaje|desarrollo|evolutiv|infan|adolesc|escolar',
    ),
    ('so', r'social|comunitari|grupo'),
    ('si', r'sist[eé]mic|famil|pareja'),
    ('ev', r'evaluaci|psicometr|psicodiagn|test|medici[oó]n'),
    ('ri', r'informe|redacci|escritura acad'),
    ('et', r'[eé]tica|deontolog'),
  ];
  for (final (id, pattern) in rules) {
    if (RegExp(pattern, caseSensitive: false).hasMatch(courseName)) return id;
  }
  return null;
}

/// Un ramo de la malla.
class Course {
  const Course({
    required this.id,
    required this.name,
    this.semester,
    this.moduleId,
  });

  factory Course.fromJson(Json json) => Course(
    id: json['id'] as String,
    name: json['name'] as String,
    semester: json['semester'] as int?,
    moduleId: json['moduleId'] as String?,
  );

  final String id;
  final String name;
  final int? semester;

  /// Módulo elegido a mano; si es `null` se adivina por el nombre.
  final String? moduleId;

  String? get relatedModule => moduleId ?? guessModule(name);

  Json toJson() => {
    'id': id,
    'name': name,
    'semester': ?semester,
    'moduleId': ?moduleId,
  };
}

/// Una clase del horario semanal.
class ClassBlock {
  const ClassBlock({
    required this.id,
    required this.course,
    required this.day,
    required this.start,
    required this.end,
    this.room = '',
  });

  factory ClassBlock.fromJson(Json json) => ClassBlock(
    id: json['id'] as String,
    course: json['course'] as String,
    day: json['day'] as int,
    start: json['start'] as String,
    end: json['end'] as String,
    room: json['room'] as String? ?? '',
  );

  final String id;
  final String course;

  /// 1 = lunes ... 7 = domingo.
  final int day;

  /// "HH:MM".
  final String start;
  final String end;
  final String room;

  int get startMinutes => toMinutes(start);
  int get endMinutes => toMinutes(end);
  int get minutes => endMinutes - startMinutes;

  Json toJson() => {
    'id': id,
    'course': course,
    'day': day,
    'start': start,
    'end': end,
    if (room.isNotEmpty) 'room': room,
  };
}

/// Tipo de actividad de la agenda.
enum EventType {
  exam('prueba', 'Prueba', 'coral'),
  deliverable('entrega', 'Entrega', 'amber'),
  study('estudio', 'Estudio', 'blue'),
  supervision('supervision', 'Supervisión', 'indigo'),
  other('otro', 'Otro', 'gray');

  const EventType(this.code, this.label, this.color);

  final String code;
  final String label;

  /// Nombre del color de acento.
  final String color;

  /// Pruebas y entregas: lo que se muestra en "Próximas evaluaciones".
  bool get isEvaluation => this == exam || this == deliverable;

  static EventType fromCode(String code) =>
      values.firstWhere((t) => t.code == code, orElse: () => other);
}

/// Una actividad de la agenda: prueba, entrega, estudio...
class AgendaEvent {
  const AgendaEvent({
    required this.id,
    required this.type,
    required this.title,
    required this.start,
    this.minutes = 60,
    this.detail = '',
    this.course,
  });

  factory AgendaEvent.fromJson(Json json) => AgendaEvent(
    id: json['id'] as String,
    type: EventType.fromCode(json['type'] as String),
    title: json['title'] as String,
    start: DateTime.parse(json['start'] as String),
    minutes: json['minutes'] as int? ?? 60,
    detail: json['detail'] as String? ?? '',
    course: json['course'] as String?,
  );

  final String id;
  final EventType type;
  final String title;
  final DateTime start;
  final int minutes;
  final String detail;

  /// Ramo relacionado (opcional).
  final String? course;

  Json toJson() => {
    'id': id,
    'type': type.code,
    'title': title,
    'start': start.toIso8601String(),
    'minutes': minutes,
    if (detail.isNotEmpty) 'detail': detail,
    'course': ?course,
  };
}

/// Bloques seguidos del mismo ramo y sala unidos (p. ej. 11:30–13:00 +
/// 13:10–14:40 se muestran como 11:30–14:40).
class MergedBlock {
  MergedBlock(ClassBlock first)
    : course = first.course,
      day = first.day,
      room = first.room,
      start = first.start,
      end = first.end,
      ids = [first.id];

  final String course;
  final int day;
  final String room;
  final String start;
  String end;
  final List<String> ids;

  int get startMinutes => toMinutes(start);
  int get endMinutes => toMinutes(end);
  int get minutes => endMinutes - startMinutes;
}

/// La carrera de la persona: universidad, semestre, malla y horario.
///
/// Se guarda sola en el teléfono, igual que el progreso.
class Career extends ChangeNotifier {
  Career({ProgressStore? store, DateTime Function()? clock, Random? random})
    : _store = store ?? MemoryProgressStore(),
      now = clock ?? DateTime.now,
      _random = random ?? Random();

  static Future<Career> load(
    ProgressStore store, {
    DateTime Function()? clock,
  }) async {
    final career = Career(store: store, clock: clock);
    final data = await store.load();
    if (data != null) career._read(data);
    return career;
  }

  final ProgressStore _store;
  final DateTime Function() now;
  final Random _random;

  String _university = '';
  int _semester = 1;
  final List<Course> _courses = [];
  final List<ClassBlock> _classes = [];
  final List<AgendaEvent> _events = [];

  String get university => _university;
  int get semester => _semester;
  List<Course> get courses => List.unmodifiable(_courses);
  List<ClassBlock> get classes => List.unmodifiable(_classes);
  List<AgendaEvent> get events => List.unmodifiable(_events);
  bool get isEmpty => _courses.isEmpty && _classes.isEmpty;

  String newId(String prefix) =>
      '$prefix${now().microsecondsSinceEpoch.toRadixString(36)}'
      '${_random.nextInt(1 << 20).toRadixString(36)}';

  @override
  void notifyListeners() {
    super.notifyListeners();
    _store.save(toJson());
  }

  Json toJson() => {
    'version': 1,
    'university': _university,
    'semester': _semester,
    'courses': [for (final c in _courses) c.toJson()],
    'classes': [for (final c in _classes) c.toJson()],
    'events': [for (final e in _events) e.toJson()],
  };

  void _read(Json data) {
    _university = data['university'] as String? ?? '';
    _semester = data['semester'] as int? ?? 1;
    _courses.addAll([
      for (final c in data['courses'] as List<dynamic>? ?? const [])
        Course.fromJson(c as Json),
    ]);
    _classes.addAll([
      for (final c in data['classes'] as List<dynamic>? ?? const [])
        ClassBlock.fromJson(c as Json),
    ]);
    _events.addAll([
      for (final e in data['events'] as List<dynamic>? ?? const [])
        AgendaEvent.fromJson(e as Json),
    ]);
  }

  // --- Agenda ---

  void saveEvent(AgendaEvent event) {
    final i = _events.indexWhere((e) => e.id == event.id);
    if (i >= 0) {
      _events[i] = event;
    } else {
      _events.add(event);
    }
    notifyListeners();
  }

  void deleteEvent(String id) {
    _events.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  /// Actividades de un día, ordenadas por hora.
  List<AgendaEvent> eventsOn(DateTime day) =>
      _events
          .where(
            (e) =>
                e.start.year == day.year &&
                e.start.month == day.month &&
                e.start.day == day.day,
          )
          .toList()
        ..sort((a, b) => a.start.compareTo(b.start));

  bool hasEventsOn(DateTime day) => eventsOn(day).isNotEmpty;

  /// Pruebas y entregas desde hoy hasta dentro de [days] días.
  List<AgendaEvent> upcomingEvaluations({int days = 14}) {
    final t = now();
    final from = DateTime(t.year, t.month, t.day);
    final to = DateTime(t.year, t.month, t.day + days + 1);
    return _events
        .where(
          (e) =>
              e.type.isEvaluation &&
              !e.start.isBefore(from) &&
              e.start.isBefore(to),
        )
        .toList()
      ..sort((a, b) => a.start.compareTo(b.start));
  }

  // --- Carrera ---

  void setInfo({required String university, required int semester}) {
    _university = university.trim();
    _semester = semester.clamp(1, 14);
    notifyListeners();
  }

  /// Ramos del semestre actual.
  List<Course> get semesterCourses =>
      _courses.where((c) => c.semester == _semester).toList();

  /// Módulos relacionados con los ramos del semestre y las clases.
  List<String> get semesterModuleIds => {
    for (final c in semesterCourses) ?c.relatedModule,
    for (final b in _classes) ?_moduleForCourseName(b.course),
  }.toList();

  String? _moduleForCourseName(String name) {
    for (final c in _courses) {
      if (c.name.toLowerCase() == name.toLowerCase()) return c.relatedModule;
    }
    return guessModule(name);
  }

  /// Módulo relacionado con una clase.
  String? moduleForClass(String courseName) => _moduleForCourseName(courseName);

  void saveCourse(Course course) {
    final i = _courses.indexWhere((c) => c.id == course.id);
    if (i >= 0) {
      _courses[i] = course;
    } else {
      _courses.add(course);
    }
    notifyListeners();
  }

  void deleteCourse(String id) {
    _courses.removeWhere((c) => c.id == id);
    notifyListeners();
  }

  /// Agrega varios ramos de una vez (por ejemplo, desde texto pegado).
  /// No repite ramos con el mismo nombre. Devuelve cuántos se agregaron.
  int addCourses(List<({String name, int? semester})> list) {
    final existing = {for (final c in _courses) c.name.toLowerCase()};
    var added = 0;
    for (final item in list) {
      if (existing.add(item.name.toLowerCase())) {
        _courses.add(
          Course(id: newId('c'), name: item.name, semester: item.semester),
        );
        added++;
      }
    }
    if (added > 0) notifyListeners();
    return added;
  }

  // --- Horario ---

  void saveClass(ClassBlock block) {
    final i = _classes.indexWhere((c) => c.id == block.id);
    if (i >= 0) {
      _classes[i] = block;
    } else {
      _classes.add(block);
    }
    notifyListeners();
  }

  void deleteClass(String id) {
    _classes.removeWhere((c) => c.id == id);
    notifyListeners();
  }

  ClassBlock? classById(String id) {
    for (final c in _classes) {
      if (c.id == id) return c;
    }
    return null;
  }

  /// Clases de un día, ordenadas y unidas si son seguidas.
  List<MergedBlock> blocksOn(int day) {
    final list = _classes.where((c) => c.day == day).toList()
      ..sort((a, b) => a.startMinutes.compareTo(b.startMinutes));
    final out = <MergedBlock>[];
    for (final c in list) {
      final prev = out.isEmpty ? null : out.last;
      if (prev != null &&
          prev.course.toLowerCase() == c.course.toLowerCase() &&
          prev.room == c.room &&
          c.startMinutes - prev.endMinutes <= 15) {
        prev
          ..end = c.end
          ..ids.add(c.id);
      } else {
        out.add(MergedBlock(c));
      }
    }
    return out;
  }

  /// Minutos de clase a la semana.
  int get weeklyMinutes => _classes.fold(0, (sum, c) => sum + c.minutes);

  /// Clase en curso y siguiente clase de hoy.
  ({MergedBlock? current, MergedBlock? next}) nowNext() {
    final t = now();
    final m = t.hour * 60 + t.minute;
    final today = blocksOn(t.weekday);
    MergedBlock? current, next;
    for (final b in today) {
      if (b.startMinutes <= m && m < b.endMinutes) current ??= b;
      if (b.startMinutes > m) next ??= b;
    }
    return (current: current, next: next);
  }

  /// Borra la malla y el horario.
  void clear() {
    _courses.clear();
    _classes.clear();
    _events.clear();
    notifyListeners();
  }
}

/// Lee una malla pegada como texto: líneas como "3er semestre" o
/// "Semestre 3" cambian el semestre, y el resto de las líneas son ramos.
List<({String name, int? semester})> parseCurriculumText(String text) {
  final header = RegExp(
    r'^(\d{1,2})\s*[.°ºo]*\s*(?:er|do|ro|to|vo|no|mo)?\s*(?:semestre|sem\.?)\b'
    r'|^semestre\s*(\d{1,2})\b',
    caseSensitive: false,
  );
  final hasLetter = RegExp('[a-záéíóúñ]', caseSensitive: false);
  int? semester;
  final out = <({String name, int? semester})>[];
  for (final raw in text.split(RegExp(r'\r?\n'))) {
    final line = raw.trim();
    if (line.isEmpty) continue;
    final m = header.firstMatch(line);
    if (m != null) {
      semester = int.tryParse(m.group(1) ?? m.group(2) ?? '');
      continue;
    }
    if (line.length >= 5 && line.length <= 80 && hasLetter.hasMatch(line)) {
      out.add((name: line, semester: semester));
    }
  }
  return out;
}

/// Hace disponible la [Career] y redibuja quien la usa cuando cambia.
class CareerScope extends InheritedNotifier<Career> {
  const CareerScope({super.key, required Career career, required super.child})
    : super(notifier: career);

  static Career of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<CareerScope>();
    assert(scope != null, 'No hay un CareerScope sobre este widget.');
    return scope!.notifier!;
  }
}
