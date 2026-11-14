import 'progress.dart';

/// Día calendario (sin hora).
DateTime dayOf(DateTime t) => DateTime(t.year, t.month, t.day);

/// Lunes de la semana de [t].
DateTime weekStart(DateTime t) {
  final d = dayOf(t);
  return d.subtract(Duration(days: d.weekday - DateTime.monday));
}

/// Racha y constancia calculadas a partir de la actividad.
///
/// Un día cuenta para la racha si se terminó al menos un quiz, práctica o
/// mazo de tarjetas ese día. Si pasa un día completo sin actividad, la
/// racha vuelve a cero.
extension StreakStats on Progress {
  /// Cantidad de actividades por día.
  Map<DateTime, int> get activityByDay {
    final counts = <DateTime, int>{};
    for (final a in activities) {
      final d = dayOf(a.at);
      counts[d] = (counts[d] ?? 0) + 1;
    }
    return counts;
  }

  bool get activeToday => activityByDay.containsKey(dayOf(now()));

  /// Días seguidos con actividad hasta hoy. Si hoy todavía no hay
  /// actividad, cuenta hasta ayer (la racha sigue viva hasta medianoche).
  int get currentStreak {
    final counts = activityByDay;
    var d = dayOf(now());
    if (!counts.containsKey(d)) d = _previousDay(d);
    var n = 0;
    while (counts.containsKey(d)) {
      n++;
      d = _previousDay(d);
    }
    return n;
  }

  /// Racha más larga de la historia.
  int get bestStreak {
    final days = activityByDay.keys.toList()..sort();
    var best = 0, run = 0;
    DateTime? prev;
    for (final d in days) {
      run = prev != null && _nextDay(prev) == d ? run + 1 : 1;
      if (run > best) best = run;
      prev = d;
    }
    return best;
  }

  /// Promedio de las notas registradas, o `null` si no hay ninguna.
  int? get averageScore {
    final scores = [
      for (final a in activities)
        if (a.score != null) a.score!,
    ];
    if (scores.isEmpty) return null;
    return (scores.reduce((a, b) => a + b) / scores.length).round();
  }
}

// Se suma o resta un día con el calendario (no 24 horas) para no fallar
// en los cambios de horario de verano.
DateTime _previousDay(DateTime d) => DateTime(d.year, d.month, d.day - 1);
DateTime _nextDay(DateTime d) => DateTime(d.year, d.month, d.day + 1);

/// Intensidad del cuadro del calendario: 0 nada, 1, 2, 3–4 y 5 o más.
int heatLevel(int count) => switch (count) {
  <= 0 => 0,
  1 => 1,
  2 => 2,
  <= 4 => 3,
  _ => 4,
};

const monthNames = [
  'enero',
  'febrero',
  'marzo',
  'abril',
  'mayo',
  'junio',
  'julio',
  'agosto',
  'septiembre',
  'octubre',
  'noviembre',
  'diciembre',
];

const weekdayNames = [
  'lunes',
  'martes',
  'miércoles',
  'jueves',
  'viernes',
  'sábado',
  'domingo',
];

/// "viernes 14 de noviembre"
String longDate(DateTime d) =>
    '${weekdayNames[d.weekday - 1]} ${d.day} de ${monthNames[d.month - 1]}';
