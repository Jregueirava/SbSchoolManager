import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";

import "package:sbschoolmanager_app/models/clase_skate.dart";
import "package:sbschoolmanager_app/models/horario.dart";
import "package:sbschoolmanager_app/models/profesor.dart";
import "package:sbschoolmanager_app/shared/widgets/horario_hoy_card.dart";

void main() {
  testWidgets("HorarioHoyCard muestra hora, clase y profesor", (tester) async {
    final horario = Horario(
      claseSkate: ClaseSkate(
        profesor: Profesor(
          nombre: "Jesus",
          apellido: "Regueira",
          dni: "13579246X",
          anosExperiencia: 8,
        ),
        tipoClase: "Street Skate",
        tarifa: 25,
      ),
      fecha: "2026-12-07",
      dia: "Lunes",
      hora: "18:00:00",
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: HorarioHoyCard(horario: horario)),
      ),
    );

    // La hora se muestra sin segundos.
    expect(find.text("18:00"), findsOneWidget);
    expect(find.text("Street Skate"), findsOneWidget);
    expect(find.text("Prof. Jesus Regueira"), findsOneWidget);
  });
}
