import "package:flutter/material.dart" hide Material;
import "package:flutter/services.dart";
import "../../config/app_colors.dart";
import "../../models/alumno.dart";
import "../../models/material.dart";
import "../../services/material_service.dart";

class MaterialFormScreen  extends StatefulWidget{
  const MaterialFormScreen({super.key, required this.alumno, this.material});

  final Alumno alumno;

  // Si es null se crea un material nuevo; si no, se edita este.
  final Material? material;

  @override
  State<MaterialFormScreen> createState() => _MaterialFormScreenState();
}

class _MaterialFormScreenState extends State<MaterialFormScreen>{
  final _formKey = GlobalKey<FormState>();
  final _materialService = MaterialService();

  late final _tipoController = TextEditingController(
    text: widget.material?.tipoMaterial,
  );
  late final _precioController = TextEditingController(
    text: widget.material?.precio.toString(),
  );
  late final _tiempoController = TextEditingController(
    text: widget.material?.tiempo.toString(),
  );

  bool _isSaving = false;

  bool get _isEditing => widget.material != null;

  @override
  void dispose(){
    _tipoController.dispose();
    _precioController.dispose();
    _tiempoController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if(!_formKey.currentState!.validate()){
      return;
    }

    setState(() => _isSaving = true);

    final material = Material(
      codMaterial: widget.material?.codMaterial,
      alumno: widget.alumno,
      tipoMaterial: _tipoController.text.trim(),
      precio: double.parse(_precioController.text.replaceAll(",", ".")),
      tiempo: int.parse(_tiempoController.text),
    );

    try{
      if(_isEditing){
        await _materialService.actualizar(material);
      } else{
        await _materialService.crear(material);
      }
      if(!mounted) return;
      Navigator.of(context).pop(true);
    } catch(_){
      if(!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No se pudo guardar el material")),
      );
    }
  }
  String? _validateRequired(String? value){
    if(value == null || value.trim().isEmpty){
      return "Campo obligatorio";
    }
    return null;
  }

  String? _validatePrecio(String? value){
    final requiredError = _validateRequired(value);
    if(requiredError != null) return requiredError;

    final precio = double.tryParse(value!.replaceAll(",", "."));
    if(precio == null || precio <= 0){
      return "Introduce un número mayor que 0";
    }
    return null;
  }

  String? _validateTiempo(String? value){
    final requiredError = _validateRequired(value);
    if(requiredError != null) return requiredError;

    final tiempo = int.tryParse(value!);
    if(tiempo == null || tiempo <= 0){
      return "Introduce un número de días mayor que 0";
    }
    return null;
  }

  @override
  Widget build(BuildContext context){
    final alumno = widget.alumno;

    return Scaffold(
      backgroundColor: AppColors.grisFondo,
      appBar: AppBar(
        title: Text(_isEditing ? "Editar material" : "Nuevo material"),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.blanco,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text("${alumno.nombre} ${alumno.apellido}",
            style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.grisOscuro,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _tipoController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: "Tipo de material",
                border: OutlineInputBorder(),
              ),
              validator: _validateRequired,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _precioController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: "Precio (€)",
                border: OutlineInputBorder(),
              ),
              validator: _validatePrecio,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _tiempoController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: "Tiempo (días)",
                border: OutlineInputBorder(),
              ),
              validator: _validateTiempo,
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
              ) : Text(_isEditing ? "Guardar cambios" : "Guardar material"),
            ),
          ],
        ),
      ),
    );
  }
}