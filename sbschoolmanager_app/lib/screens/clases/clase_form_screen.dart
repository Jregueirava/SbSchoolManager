import "package:flutter/material.dart";
import "../../config/app_colors.dart";
import "../../config/duracion_clase.dart";
import "../../config/tipo_clase.dart";
import "../../models/clase_skate.dart";
import "../../models/profesor.dart";
import "../../services/clase_skate_service.dart";
import "../../services/profesor_service.dart";

class ClaseFormScreen extends StatefulWidget {
  const ClaseFormScreen({super.key});

  @override
  State<ClaseFormScreen> createState() => _ClaseFormScreenState();
}

class _ClaseFormScreenState extends State<ClaseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _tarifaController = TextEditingController();

  final _claseService = ClaseSkateService();
  final _profesorService = ProfesorService();

  late final Future<List<Profesor>> _profesoresFuture;
  TipoClase? _tipo;
  DuracionClase? _duracion;
  Profesor? _profesor;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _profesoresFuture = _profesorService.obtenerTodos();
  }

  @override
  void dispose() {
    _tarifaController.dispose();
    super.dispose();
  }

  void _onDuracionChanged(DuracionClase? duracion) {
    setState(() {
      _duracion = duracion;
      _tarifaController.text = duracion?.tarifa.toStringAsFixed(2) ?? "";
    });
  }

  void _mostrarMensaje(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensaje)),
    );
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final tipo = _tipo;
    final duracion = _duracion;
    final profesor = _profesor;

    if (tipo == null || duracion == null || profesor == null) {
      _mostrarMensaje("Completa todos los campos");
      return;
    }

    setState(() => _isSaving = true);

    final clase = ClaseSkate(
      profesor: profesor,
      tipoClase: tipo.nombre,
      tarifa: duracion.tarifa,
    );

    try {
      await _claseService.crear(clase);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      _mostrarMensaje("No se pudo guardar la clase");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.grisFondo,
      appBar: AppBar(
        title: const Text("Nueva clase"),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.blanco,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<TipoClase>(
              initialValue: _tipo,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: "Tipo de clase",
                border: OutlineInputBorder(),
              ),
              items: TipoClase.values
                  .map(
                    (tipo) => DropdownMenuItem<TipoClase>(
                      value: tipo,
                      child: Text(tipo.nombre),
                    ),
                  )
                  .toList(),
              onChanged: (valor) => setState(() => _tipo = valor),
              validator: (valor) => valor == null ? "Selecciona un tipo" : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<DuracionClase>(
              initialValue: _duracion,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: "Duración",
                border: OutlineInputBorder(),
              ),
              items: DuracionClase.values
                  .map(
                    (duracion) => DropdownMenuItem<DuracionClase>(
                      value: duracion,
                      child: Text(duracion.texto),
                    ),
                  )
                  .toList(),
              onChanged: _onDuracionChanged,
              validator: (valor) =>
                  valor == null ? "Selecciona una duración" : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _tarifaController,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: "Tarifa (€)",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            FutureBuilder<List<Profesor>>(
              future: _profesoresFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const LinearProgressIndicator();
                }

                if (snapshot.hasError) {
                  return const Text(
                    "No se pudieron cargar los profesores",
                    style: TextStyle(color: AppColors.grisMedio),
                  );
                }

                final profesores = snapshot.data ?? [];

                return DropdownButtonFormField<Profesor>(
                  initialValue: _profesor,
                  decoration: const InputDecoration(
                    labelText: "Profesor",
                    border: OutlineInputBorder(),
                  ),
                  items: profesores
                      .map(
                        (profesor) => DropdownMenuItem<Profesor>(
                          value: profesor,
                          child: Text("${profesor.nombre} ${profesor.apellido}"),
                        ),
                      )
                      .toList(),
                  onChanged: (value) => setState(() => _profesor = value),
                  validator: (value) =>
                      value == null ? "Selecciona un profesor" : null,
                );
              },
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
                  : const Text("Guardar clase"),
            ),
          ],
        ),
      ),
    );
  }
}