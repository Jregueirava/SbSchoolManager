import "package:flutter/material.dart" hide Material;
import "../../config/app_colors.dart";
import "../../models/alumno.dart";
import "../../models/material.dart";
import "../../services/material_service.dart";
import "../../config/tipo_material.dart";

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

  late TipoMaterial? _tipo = TipoMaterial.porNombre(
    widget.material?.tipoMaterial,
  );
  bool _isSaving = false;

  bool get _isEditing => widget.material != null;


  Future<void> _submit() async {
    if(!(_formKey.currentState?.validate() ?? false)) return;

    final tipo = _tipo;
    if(tipo == null) return;

    setState(() => _isSaving = true);

    final material = Material(
      codMaterial: widget.material?.codMaterial,
      alumno: widget.alumno,
      tipoMaterial: tipo.nombre,
      precio: tipo.precioDia,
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


Widget _buildPrecio() {
  final tipo = _tipo;
  if (tipo == null) return const SizedBox.shrink();

  return Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Text(
        "Precio por día: ${tipo.precioDia.toStringAsFixed(2)} €",
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: AppColors.primary,
        ),
      ),
    ),
  );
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
            DropdownButtonFormField<TipoMaterial>(
              initialValue: _tipo,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: "Tipo de material",
                border: OutlineInputBorder(),
              ),
              items: TipoMaterial.values
                  .map(
                    (tipo) => DropdownMenuItem<TipoMaterial>(
                      value: tipo,
                      child: Text(tipo.nombre),
                    ),
                  )
                  .toList(),
              onChanged: (valor) => setState(() => _tipo = valor),
              validator: (valor) => valor == null ? "Selecciona un material" : null,
            ),
            const SizedBox(height: 16),
            _buildPrecio(),
            const SizedBox(height: 24),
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