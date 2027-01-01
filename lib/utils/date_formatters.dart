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
const _monthsFull = [
  'Enero',
  'Febrero',
  'Marzo',
  'Abril',
  'Mayo',
  'Junio',
  'Julio',
  'Agosto',
  'Septiembre',
  'Octubre',
  'Noviembre',
  'Diciembre',
];

bool isSameCalendarDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

DateTime addCalendarDays(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);

String weekdayShortEs(DateTime date) => _weekdaysShort[date.weekday - 1];

String weekdayFullEs(DateTime date) => _weekdaysFull[date.weekday - 1];

String monthShortEs(DateTime date) => _monthsShort[date.month - 1];

/// Ejemplo: `Enero 2027`.
String formatMonthYearEs(DateTime date) =>
    '${_monthsFull[date.month - 1]} ${date.year}';

/// Etiqueta legible para la máscara semanal de 7 bits (bit 0 = lunes .. bit 6 = domingo).
String formatFrequencyMaskEs(int mask) {
  if ((mask & 127) == 127) return 'Todos los días';
  if ((mask & 127) == 31) return 'Lun–Vie';
  if ((mask & 127) == 96) return 'Fines de semana';
  const initials = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];
  final active = <String>[];
  for (var i = 0; i < 7; i++) {
    if ((mask & (1 << i)) != 0) active.add(initials[i]);
  }
  return active.isEmpty ? 'Sin días' : active.join(' · ');
}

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
