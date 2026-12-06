class DiasSemana {
  const DiasSemana._();

  static const List<String> todos = [
    "Lunes",
    "Martes",
    "Miércoles",
    "Jueves",
    "Viernes",
    "Sábado",
    "Domingo",
  ];

// Próxima fecha (hoy incluido) en la que cae el [dia] indicado.
// Devuelve null si el nombre del día no está en [todos].
static DateTime? proximaFecha(String dia) {
  final indice = todos.indexOf(dia);
  if (indice == -1) return null;

  final hoy = DateTime.now();
  final diasHasta = (indice + 1 - hoy.weekday) % 7;

  return DateTime(hoy.year, hoy.month, hoy.day + diasHasta);
}

  //Posición del día de la semana 0 -> lunes
  static indiceDe(String dia) => todos.indexOf(dia);
}