// Duraciones disponibles y la tarifa fija de cada una.
enum DuracionClase {
  unaHora("1 hora", 1, 10),
  horaYMedia("1 hora y media", 1.5, 15),
  dosHoras("2 horas", 2, 20);

  const DuracionClase(this.texto, this.horas, this.tarifa);

  final String texto;
  final double horas;
  final double tarifa;

  static DuracionClase? porHoras(double? horas) {
    for (final duracion in values) {
      if (duracion.horas == horas) return duracion;
    }
    return null;
  }
}