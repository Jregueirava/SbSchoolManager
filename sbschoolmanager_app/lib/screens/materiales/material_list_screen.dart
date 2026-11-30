import "package:flutter/material.dart" hide Material;
import "../../config/app_colors.dart";
import "../../models/material.dart";
import "../../models/alumno.dart";
import "../../services/material_service.dart";
import "material_form_screen.dart";

class MaterialListScreen extends StatefulWidget {
  const MaterialListScreen({super.key, required this.alumno});

  // si es null se muestra el material de todos los alumnos.
  final Alumno? alumno;

  @override
  State<MaterialListScreen> createState() => _MaterialListScreenState();
}

class _MaterialListScreenState extends State<MaterialListScreen>{
  final _materialService = MaterialService();
  late Future<List<Material>> _materialesFuture;

  @override
  void initState(){
    super.initState();
    _materialesFuture = _loadMateriales();
  }

  Future<List<Material>> _loadMateriales(){
    final alumno = widget.alumno;
    if(alumno == null){
      return _materialService.obtenerTodos();
    }
    return _materialService.obtenerPorAlumno(alumno.codAlumno!);
  }

  void _reaload(){
    setState((){
      _materialesFuture = _loadMateriales();
    });
  }

  Future<void> _openForm({Material? material}) async{
    final alumno = material?.alumno ?? widget.alumno;
    if(alumno == null) return;

    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => MaterialFormScreen(alumno: alumno, material: material),
      ),
    );

    if(saved == true){
      _reaload();
    }
  }

  Future<void> _confirmAndDelete(Material material) async{
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Eliminar material"),
        content: Text(
          "¿Seguro que quieres eliminar ${material.tipoMaterial} ?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text("Cancelar"),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text("Elimianr"),
          ),
        ],
      ),
    );

    if(confirmed != true) return;

    try{
      await _materialService.eliminar(material.codMaterial!);
      if(!mounted) return;
      _reaload();
    } catch(_){
      if(!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No se pudo eliminar el material")),
      );
    }
  }

  String get _titulo {
    final alumno = widget.alumno;

    return alumno == null ? "Material" : "Material de ${alumno.nombre}";
  }

  @override
  Widget build(BuildContext context){
    return Scaffold(
      backgroundColor: AppColors.grisFondo,
      appBar: AppBar(
        title: Text(_titulo),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.blanco,
      ),
      floatingActionButton: widget.alumno == null ? null :FloatingActionButton(
        onPressed: _openForm,
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.blanco,
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<Material>> (
        future: _materialesFuture,
        builder: (context, snapshot){
          if(snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if(snapshot.hasError){
            return const Center(
              child: Text(
                "Error al cargar el material",
                style: TextStyle(color: AppColors.grisMedio),
              ),
            );
          }
          
          final materiales = snapshot.data ?? [];

          if(materiales.isEmpty){
            return const Center(
              child: Text(
                "Este alumno no tiene material todavía",
                style: TextStyle(color: AppColors.grisMedio),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: materiales.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index){
              final material = materiales[index];
              return _MaterialCard(
                material: material,
                mostrarAlumno: widget.alumno == null,
                onTap: () => _openForm(material: material),
                onDelete: () => _confirmAndDelete(material),
              );
            },
          );
        },
      ),
    );
  }
}

class _MaterialCard extends StatelessWidget {
  const _MaterialCard({
    required this.material,
    required this.onTap,
    required this.onDelete,
    this.mostrarAlumno = false,
  });

  final Material material;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final bool mostrarAlumno;

  String get _tiempoTexto{
    return material.tiempo == 1 ? "1 día" : "${material.tiempo} dias";
  }

  @override
  Widget build(BuildContext context){
    return Card(
      color: AppColors.blanco,
      child: ListTile(
        onTap: onTap,
        leading: const CircleAvatar(
          backgroundColor: AppColors.primarySoft,
          child: Icon(Icons.inventory_2_outlined, color: AppColors.primary),
        ),
        title: Text(
          material.tipoMaterial,
          style: const TextStyle(
            color: AppColors.grisOscuro,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          [
            if(mostrarAlumno)
            "${material.alumno.nombre} ${material.alumno.apellido}",
            "${material.precio.toStringAsFixed(2)} €",
            _tiempoTexto,
          ].join(" · "),
          style: const TextStyle(color: AppColors.grisMedio),
        ),
        trailing: IconButton(
          tooltip: "Eliminar material",
          icon: const Icon(Icons.delete_outline),
          color: AppColors.grisMedio,
          onPressed: onDelete,
        ),
      ),
    );
  }
}