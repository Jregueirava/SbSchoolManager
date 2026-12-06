// Tipos de clase disponibles.
enum TipoClase {
  ramp("Ramp"),
  street("Street");

  const TipoClase(this.nombre);

  final String nombre;

  static TipoClase? porNombre(String? nombre) {
    for (final tipo in values) {
      if (tipo.nombre.toLowerCase() == nombre?.toLowerCase()) return tipo;
    }
    return null;
  }
}