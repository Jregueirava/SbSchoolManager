import "package:flutter/material.dart";
import "../../config/app_colors.dart";
import "../../config/dias_semana.dart";
import "../../core/utils/fecha_formato.dart";
import "../../models/clase_skate.dart";
import "../../models/horario.dart";
import "../../services/horario_service.dart";

class HorarioFormScreen extends StatefulWidget {
  const HorarioFormScreen({super.key, required this.claseSkate});

  final ClaseSkate claseSkate;

  @override
  State<HorarioFormScreen> createState() => _HorarioFormScreenState();
}

class _HorarioFormScreenState extends State<HorarioFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fechaController = TextEditingController();
  final _horaController = TextEditingController();
  final _horarioService = HorarioService();

  DateTime? _fecha;
  TimeOfDay? _hora;
  bool _isSaving = false;

  @override
  void dispose() {
    _fechaController.dispose();
    _horaController.dispose();
    super.dispose();
  }

  String _formatHora(TimeOfDay time) {
    final hours = time.hour.toString().padLeft(2, "0");
    final minutes = time.minute.toString().padLeft(2, "0");
    return "$hours:$minutes";
  }

  void _mostrarMensaje(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensaje)),
    );
  }

  Future<void> _pickFecha() async {
    final ahora = DateTime.now();
    final hoy = DateTime(ahora.year, ahora.month, ahora.day);

    final picked = await showDatePicker(
      context: context,
      initialDate: _fecha ?? hoy,
      firstDate: hoy,
      lastDate: DateTime(2100),
    );

    if (picked == null || !mounted) return;

    setState(() {
      _fecha = picked;
      _fechaController.text = FechaFormato.paraPantalla(picked);
    });
  }

  Future<void> _pickHora() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _hora ?? const TimeOfDay(hour: 18, minute: 0),
    );

    if (picked == null || !mounted) return;

    setState(() {
      _hora = picked;
      _horaController.text = _formatHora(picked);
    });
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final fecha = _fecha;
    final hora = _hora;

    if (fecha == null || hora == null) {
      _mostrarMensaje("Selecciona la fecha y la hora");
      return;
    }

    setState(() => _isSaving = true);

    final horario = Horario(
      claseSkate: widget.claseSkate,
      fecha: FechaFormato.paraApi(fecha),
      dia: DiasSemana.todos[fecha.weekday - 1],
      hora: "${_formatHora(hora)}:00",
    );

    try {
      await _horarioService.crear(horario);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      _mostrarMensaje("No se pudo guardar el horario");
    }
  }

  @override
  Widget build(BuildContext context) {
    final clase = widget.claseSkate;
    final fecha = _fecha;

    return Scaffold(
      backgroundColor: AppColors.grisFondo,
      appBar: AppBar(
        title: const Text("Nuevo horario"),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.blanco,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              clase.tipoClase,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.grisOscuro,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _fechaController,
              readOnly: true,
              onTap: _pickFecha,
              decoration: InputDecoration(
                labelText: "Fecha",
                border: const OutlineInputBorder(),
                suffixIcon: const Icon(Icons.calendar_today),
                helperText:
                    fecha == null ? null : DiasSemana.todos[fecha.weekday - 1],
              ),
              validator: (value) =>
                  (value == null || value.isEmpty) ? "Selecciona una fecha" : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _horaController,
              readOnly: true,
              onTap: _pickHora,
              decoration: const InputDecoration(
                labelText: "Hora",
                border: OutlineInputBorder(),
                suffixIcon: Icon(Icons.schedule),
              ),
              validator: (value) =>
                  (value == null || value.isEmpty) ? "Selecciona una hora" : null,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _isSaving ? null : _submit,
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
                  : const Text("Guardar horario"),
            ),
          ],
        ),
      ),
    );
  }
}