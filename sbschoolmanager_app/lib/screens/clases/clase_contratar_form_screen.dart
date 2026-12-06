import "package:flutter/material.dart";
import "../../config/app_colors.dart";
import "../../core/utils/fecha_formato.dart";
import "../../models/alumno.dart";
import "../../models/clase_skate.dart";
import "../../models/contratar.dart";
import "../../models/horario.dart";
import "../../services/clase_skate_service.dart";
import "../../services/contratar_service.dart";
import "../../services/horario_service.dart";

typedef _Sesion = ({Horario horario, DateTime fecha});

class ClaseContratarFormScreen extends StatefulWidget {
  const ClaseContratarFormScreen({super.key, required this.alumno});

  final Alumno alumno;

  @override
  State<ClaseContratarFormScreen> createState() => _ClaseContratarFormScreenState();
}

class _ClaseContratarFormScreenState extends State<ClaseContratarFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _contratarService = ContratarService();
  final _claseService = ClaseSkateService();
  final _horarioService = HorarioService();

  late final Future<List<ClaseSkate>> _clasesFuture;
  ClaseSkate? _clase;
  List<Horario> _horarios = [];
  bool _cargandoHorarios = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _clasesFuture = _cargarClasesDisponibles();
  }

  // Clases que el alumno todavía no ha contratado.
  Future<List<ClaseSkate>> _cargarClasesDisponibles() async {
    final codAlumno = widget.alumno.codAlumno;

    final (clases, contratadas) = await (
      _claseService.obtenerTodas(),
      codAlumno == null
          ? Future.value(<Contratar>[])
          : _contratarService.obtenerPorAlumno(codAlumno),
    ).wait;

    final codigosContratados = contratadas
        .map((contrato) => contrato.claseSkate.codClaseSkate)
        .toSet();

    return clases
        .where((clase) => !codigosContratados.contains(clase.codClaseSkate))
        .toList();
  }

  // Sesiones de la clase que todavía no han pasado, de la más cercana a la más lejana.
  List<_Sesion> get _sesiones {
    final ahora = DateTime.now();
    final hoy = DateTime(ahora.year, ahora.month, ahora.day);

    return _horarios
        .map((horario) => (horario: horario, fecha: horario.fechaDate))
        .where((sesion) => !sesion.fecha.isBefore(hoy))
        .toList()
      ..sort((a, b) => a.fecha.compareTo(b.fecha));
  }

  bool get _puedeContratar =>
      _clase != null && _sesiones.isNotEmpty && !_isSaving;

  String _horaCorta(String hora) {
    return hora.length >= 5 ? hora.substring(0, 5) : hora;
  }

  void _mostrarMensaje(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensaje)),
    );
  }

  Future<void> _onClaseChanged(ClaseSkate? clase) async {
    setState(() {
      _clase = clase;
      _horarios = [];
      _cargandoHorarios = clase != null;
    });

    final codClase = clase?.codClaseSkate;
    if (codClase == null) return;

    try {
      final horarios = await _horarioService.obtenerPorClase(codClase);
      if (!mounted || _clase != clase) return;

      setState(() {
        _horarios = horarios;
        _cargandoHorarios = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _cargandoHorarios = false);
      _mostrarMensaje("No se pudieron cargar los horarios de la clase");
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final clase = _clase;
    final sesiones = _sesiones;

    if (clase == null || sesiones.isEmpty) {
      _mostrarMensaje("La clase no tiene horarios disponibles");
      return;
    }

    setState(() => _isSaving = true);

    final fecha = FechaFormato.paraApi(sesiones.first.fecha);

    final contratar = Contratar(
      alumno: widget.alumno,
      claseSkate: clase,
      fechaInicio: fecha,
      fechaFin: fecha,
    );

    try {
      await _contratarService.crear(contratar);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      _mostrarMensaje("No se pudo contratar la clase");
    }
  }

  Widget _buildHorarios() {
    if (_clase == null) return const SizedBox.shrink();

    if (_cargandoHorarios) return const LinearProgressIndicator();

    final sesiones = _sesiones;

    if (sesiones.isEmpty) {
      return const Text(
        "Esta clase no tiene horarios próximos. Añade uno desde la clase.",
        style: TextStyle(color: AppColors.grisMedio),
      );
    }

    return Card(
      child: Column(
        children: [
          for (final sesion in sesiones)
            ListTile(
              leading: const Icon(Icons.schedule, color: AppColors.primary),
              title: Text(
                "${sesion.horario.dia} · "
                "${FechaFormato.paraPantalla(sesion.fecha)}",
                style: const TextStyle(
                  color: AppColors.grisOscuro,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                _horaCorta(sesion.horario.hora),
                style: const TextStyle(color: AppColors.grisMedio),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final alumno = widget.alumno;

    return Scaffold(
      backgroundColor: AppColors.grisFondo,
      appBar: AppBar(
        title: const Text("Contratar clase"),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.blanco,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              "${alumno.nombre} ${alumno.apellido}",
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.grisOscuro,
              ),
            ),
            const SizedBox(height: 16),
            FutureBuilder<List<ClaseSkate>>(
              future: _clasesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const LinearProgressIndicator();
                }

                if (snapshot.hasError) {
                  return const Text(
                    "No se pudieron cargar las clases",
                    style: TextStyle(color: AppColors.grisMedio),
                  );
                }

                final clases = snapshot.data ?? [];

                if (clases.isEmpty) {
                  return const Text(
                    "No hay clases disponibles para contratar.",
                    style: TextStyle(color: AppColors.grisMedio),
                  );
                }

                return DropdownButtonFormField<ClaseSkate>(
                  initialValue: _clase,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: "Clase",
                    border: OutlineInputBorder(),
                  ),
                  items: clases
                      .map(
                        (clase) => DropdownMenuItem<ClaseSkate>(
                          value: clase,
                          child: Text(
                            "${clase.tipoClase} · "
                            "${clase.profesor.nombre} ${clase.profesor.apellido} · "
                            "${clase.tarifa.toStringAsFixed(2)} €",
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: _onClaseChanged,
                  validator: (value) =>
                      value == null ? "Selecciona una clase" : null,
                );
              },
            ),
            const SizedBox(height: 16),
            _buildHorarios(),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _puedeContratar ? _submit : null,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isSaving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text("Contratar clase"),
            ),
          ],
        ),
      ),
    );
  }
}