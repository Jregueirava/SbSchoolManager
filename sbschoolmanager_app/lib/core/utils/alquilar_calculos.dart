import "../../models/alquilar.dart";

// Cálculos derivados de un alquiler: fecha, días importe y estado.
extension AlquilarCalculos on Alquilar{
  DateTime get inicio => _soloFecha(DateTime.parse(fechaInicio));

  DateTime get fin => _soloFecha(DateTime.parse(fechaFin));

  int get dias => fin.difference(inicio).inDays;

  // El precio del material es por día.
  double get total => dias * material.precio;

  // Un alquiler está activo mientras no haya llegado su fecha de fin.

  bool get estaActivo => !fin.isBefore(_soloFecha(DateTime.now()));
}

// Pasa la fecha a medianoche UTC para restar días sin que influya el cambio de hora.
DateTime _soloFecha(DateTime fecha){
  return DateTime.utc(fecha.year, fecha.month, fecha.day);
}
