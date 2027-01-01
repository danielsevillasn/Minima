const _weekdaysShort = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];
const _weekdaysFull = [
  'Lunes',
  'Martes',
  'Miércoles',
  'Jueves',
  'Viernes',
  'Sábado',
  'Domingo',
];
const _monthsShort = [
  'ene',
  'feb',
  'mar',
  'abr',
  'may',
  'jun',
  'jul',
  'ago',
  'sep',
  'oct',
  'nov',
  'dic',
];

bool isSameCalendarDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

DateTime addCalendarDays(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);

String weekdayShortEs(DateTime date) => _weekdaysShort[date.weekday - 1];

String weekdayFullEs(DateTime date) => _weekdaysFull[date.weekday - 1];

String monthShortEs(DateTime date) => _monthsShort[date.month - 1];

/// Ejemplo: `Viernes, 1 ene`.
String formatLongDayEs(DateTime date) =>
    '${weekdayFullEs(date)}, ${date.day} ${monthShortEs(date)}';

/// Ejemplo: `1 ene`.
String formatShortDateEs(DateTime date) =>
    '${date.day} ${monthShortEs(date)}';

/// Ejemplo: `18:00`.
String formatTime24(DateTime dateTime) {
  final h = dateTime.hour.toString().padLeft(2, '0');
  final m = dateTime.minute.toString().padLeft(2, '0');
  return '$h:$m';
}

/// Etiqueta compacta para límite de tarea respecto a [referenceDay].
String formatDueLabelEs(DateTime dueAt, DateTime referenceDay) {
  if (isSameCalendarDay(dueAt, referenceDay)) return 'Lím. Hoy';
  if (isSameCalendarDay(dueAt, addCalendarDays(referenceDay, 1))) {
    return 'Lím. Mañana';
  }
  return 'Lím. ${formatShortDateEs(dueAt)}';
}
