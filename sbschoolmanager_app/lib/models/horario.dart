import "clase_skate.dart";

class Horario {
  final int? codHorario;
  final ClaseSkate claseSkate;
  final String fecha;
  final String dia;
  final String hora;

  Horario({
    this.codHorario,
    required this.claseSkate,
    required this.fecha,
    required this.dia,
    required this.hora,
  });

  // La fecha como [DateTime], para mostrarla o compararla.
  DateTime get fechaDate => DateTime.parse(fecha);

  factory Horario.fromJson(Map<String, dynamic> json) {
    return Horario(
      codHorario: json["codHorario"],
      claseSkate: ClaseSkate.fromJson(json["claseSkate"]),
      fecha: json["fecha"],
      dia: json["dia"],
      hora: json["hora"],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (codHorario != null) "codHorario": codHorario,
      "claseSkate": claseSkate.toJson(),
      "fecha": fecha,
      "dia": dia,
      "hora": hora,
    };
  }
}