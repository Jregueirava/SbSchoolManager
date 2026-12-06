//Cátalogo fijo del material con su precio por día

enum TipoMaterial {
  casco("Casco", 8),
  rodillereas("Rodilleras", 5),
  coderas("Coderas", 5),
  skateboard("Skateboard", 10),
  pack("Pack (casco, rodilleras y coderas)", 15);

  const TipoMaterial(this.nombre, this.precioDia);

  final String nombre;
  final double precioDia;

  // Busca el tipo por nombre, devuelve null si no encuentra.
  static TipoMaterial? porNombre(String? nombre){
    for(final tipo in values){
      if(tipo.nombre.toLowerCase() == nombre?.toLowerCase()) return tipo;
    }
    return null;
  }
}