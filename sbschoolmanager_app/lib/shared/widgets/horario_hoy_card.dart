import "package:flutter/material.dart";

import "../../config/app_colors.dart";
import "../../models/horario.dart";

/// Tarjeta de una clase del día, para el panel principal.
class HorarioHoyCard extends StatelessWidget {
  const HorarioHoyCard({super.key, required this.horario});

  final Horario horario;

  /// La base de datos devuelve `18:00:00`; en pantalla basta con `18:00`.
  String get _horaCorta {
    final hora = horario.hora;
    return hora.length >= 5 ? hora.substring(0, 5) : hora;
  }

  @override
  Widget build(BuildContext context) {
    final clase = horario.claseSkate;
    final profesor = clase.profesor;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.blanco,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              _horaCorta,
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  clase.tipoClase,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.grisOscuro,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  "Prof. ${profesor.nombre} ${profesor.apellido}",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.grisMedio,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}