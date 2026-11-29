class FechaFormato {
  const FechaFormato._();

  // Formato del backend 2026-05-01
  static String paraApi(DateTime fecha){
    return "${fecha.year}-${_dosDigitos(fecha.month)}-${_dosDigitos(fecha.day)}";
  }

  // Formato de salida por pantalla
  static String paraPantalla(DateTime fecha){
    return "${_dosDigitos(fecha.day)}/${_dosDigitos(fecha.month)}/${fecha.year}";
  }

  static String _dosDigitos(int numero) => numero.toString().padLeft(2, "0");
}