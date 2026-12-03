import "package:flutter/material.dart" hide Material;
import "../../config/app_colors.dart";
import "../../core/utils/fecha_formato.dart";
import "../../models/alquilar.dart";
import "../../models/alumno.dart";
import "../../models/material.dart";
import "../../services/alquilar_service.dart";
import "../../services/material_service.dart";

class AlquilarFormScreen extends StatefulWidget{
  const AlquilarFormScreen({super.key, required this.alumno});

  final Alumno alumno;

  @override
  State<AlquilarFormScreen> createState() => _AlquilarFormScreenState();
}

class _AlquilarFormScreenState extends State<AlquilarFormScreen>{
  
  final _formKey = GlobalKey<FormState>();
  final _fechaInicioController = TextEditingController();
  final _fechaFinController = TextEditingController();
  final _alquilarService = AlquilarService();
  final _materialService = MaterialService();

  late final Future<List<Material>> _materialesFuture;
  Material? _material;
  DateTime? _fechaInicio;
  DateTime? _fechaFin;
  bool _isSaving = false;

  @override
  void initState(){
    super.initState();
    _materialesFuture = _materialService.obtenerPorAlumno(
      widget.alumno.codAlumno!,
    );
  }

  @override
  void dispose(){
    _fechaInicioController.dispose();
    _fechaFinController.dispose();
    super.dispose();
  }

  Future<void> _pickFechaInicio() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _fechaInicio ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if(picked == null || !mounted) return;

    setState(() {
      _fechaInicio = picked;
      _fechaInicioController.text = FechaFormato.paraPantalla(picked);

      // Si la fecha de fin queda antes del inico, se borra para elegirla de nuevo.
      final fechaFin = _fechaFin;
      if(fechaFin != null && fechaFin.isBefore(picked)){
        _fechaFin = null;
        _fechaFinController.clear();
      }
    });
  }

  Future<void> _pickFechaFin() async {
    final primeraFecha = _fechaInicio ?? DateTime(2020);

    final picked = await showDatePicker(
      context: context,
      initialDate: _fechaFin ?? primeraFecha,
      firstDate: primeraFecha,
      lastDate: DateTime(2100),
    );

    if(picked == null || !mounted) return;

    setState((){
      _fechaFin = picked;
      _fechaFinController.text = FechaFormato.paraPantalla(picked);
    });
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final material = _material;
    final fechaInicio = _fechaInicio;
    final fechaFin = _fechaFin;

    if (material == null || fechaInicio == null || fechaFin == null) {
      _mostrarMensaje("Selecciona un material y las fechas");
      return;
    }

    setState(() => _isSaving = true);

    final alquilar = Alquilar(
      alumno: widget.alumno,
      material: material,
      fechaInicio: FechaFormato.paraApi(fechaInicio),
      fechaFin: FechaFormato.paraApi(fechaFin),
    );

    try {
      await _alquilarService.crear(alquilar);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      debugPrint("Error al guardar alquiler: $error");
      if (!mounted) return;
      setState(() => _isSaving = false);
      _mostrarMensaje("No se pudo guardar el alquiler");
    }
  }

  void _mostrarMensaje(String mensaje){
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensaje)),
      );
  }



  String? _validateFecha(String? value){
    if(value == null || value.isEmpty){
      return "Selecciona una fecha";
    }
    return null;
  }

  @override
  Widget build(BuildContext context){
    final alumno = widget.alumno;

    return Scaffold(
      backgroundColor: AppColors.grisFondo,
      appBar: AppBar(
        title: const Text("Nuevo alquiler"),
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
            FutureBuilder<List<Material>>(
              future: _materialesFuture,
              builder: (context, snapshot){
                if(snapshot.connectionState == ConnectionState.waiting) {
                  return const LinearProgressIndicator();
                }

                if(snapshot.hasError){
                  return const Text(
                    "No se pudo cargar el material",
                    style: TextStyle(color: AppColors.grisMedio),
                  );
                }

                final materiales = snapshot.data ?? [];

                if(materiales.isEmpty){
                  return const Text(
                    "Este alumno no tiene material. Crea alguno primero.",
                    style: TextStyle(color: AppColors.grisMedio),
                  );
                }

                return DropdownButtonFormField<Material>(
                  initialValue: _material,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: "Material",
                    border: OutlineInputBorder(),
                  ),
                  items: materiales.map(
                    (material) => DropdownMenuItem<Material>(
                      value: material,
                      child: Text(
                        "${material.tipoMaterial} · ${material.precio.toStringAsFixed(2)} €",
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ).toList(),
                  onChanged: (value) => setState(() => _material = value),
                  validator: (value) => value == null ? "Selecciona un material" : null,
                );
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _fechaInicioController,
              readOnly: true,
              onTap: _pickFechaInicio,
              decoration: const InputDecoration(
                labelText: "Fecha de inicio",
                border: OutlineInputBorder(),
                suffixIcon: Icon(Icons.calendar_today),
              ),
              validator: _validateFecha,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _fechaFinController,
              readOnly: true,
              onTap: _pickFechaFin,
              decoration: const InputDecoration(
                labelText: "Fecha de fin",
                border: OutlineInputBorder(),
                suffixIcon: Icon(Icons.calendar_today),
              ),
              validator: _validateFecha,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _isSaving ? null : _submit,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isSaving ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ) : const Text ("Guardar alquiler"),
            ),
          ],
        ),
      ),
    );
  }
}

