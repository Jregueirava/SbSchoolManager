import "package:flutter/material.dart";
import "../../config/app_colors.dart";
import "../../models/profesor.dart";
import "../../services/profesor_service.dart";
import "profesor_form_screen.dart";
import "profesor_detalle_screen.dart";

class ProfesorListScreen extends StatefulWidget{
    const ProfesorListScreen({super.key});

    @override
    State<ProfesorListScreen>createState() => _ProfesorListScreenState();
}

class _ProfesorListScreenState extends State<ProfesorListScreen>{
    final _service = ProfesorService();
    late Future<List<Profesor>> _profesoresFuture;

    @override
    void initState(){
        super.initState();
       _profesoresFuture = _service.obtenerTodos();
    }

    void _cargarProfesores(){
       final future = _service.obtenerTodos();
       setState(() {
         _profesoresFuture = future;
       });
    }

    // Abre una pantalla y al volver recarga la lista
    Future<void> _abrirPantalla(Widget pantalla) async {
      await Navigator.of(context).push(MaterialPageRoute(builder: (_) => pantalla),
      );

      if(!mounted) return;
      _cargarProfesores();
    }

    Future<void> _confirmarYEliminar(Profesor profesor) async{
        final confirmado = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text("Eliminar profesor"),
            content: Text(
              "¿Seguro que quieres eliminar a " 
              "${profesor.nombre} ${profesor.apellido}?",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text("Cancelar"),
              ),
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text("Eliminar"),
              ),
            ],
          ),
        );

        if(confirmado != true) return;

        try{
          await _service.eliminar(profesor.codProfesor!);
          if(!mounted) return;
          _cargarProfesores();
        } catch(_){
          if(!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                "No se pudo eliminar. Puede que tenga clases asignadas.",
              ),
            ),
          );
        }
    }

    @override
    Widget build(BuildContext context){
        return Scaffold(
            backgroundColor: AppColors.grisFondo,
            appBar: AppBar(
                title: const Text("Profesores"),
                actions:[
                    IconButton(
                      tooltip: "Recargar",
                        icon: const Icon(Icons.refresh),
                        onPressed: _cargarProfesores,
                    ),
                ],
            ),
            body: FutureBuilder<List<Profesor>>(
                future: _profesoresFuture,
                builder: (context, snapshot){
                    if(snapshot.connectionState == ConnectionState.waiting){
                        return const Center(child: CircularProgressIndicator());
                    }
                    if(snapshot.hasError){
                        return Center(child: Text("Error al cargar los profesores", style: TextStyle(color: AppColors.grisMedio)
                        ),
                      );
                    }
                    final profesores = snapshot.data ?? [];
                    if(profesores.isEmpty){
                        return const _SinProfesores();
                    }
                    return ListView.separated(
                        padding: const EdgeInsets.all(12),
                        itemCount: profesores.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index){
                          final profesor = profesores[index];
                          return _ProfesorCard(
                            profesor: profesor,
                            onTap: () => _abrirPantalla(
                              ProfesorDetalleScreen(codProfesor: profesor.codProfesor!),
                            ),
                            onDelete: () => _confirmarYEliminar(profesor),
                          );
                        },
                    );
                }
            ),
           floatingActionButton: FloatingActionButton(
            onPressed: () => _abrirPantalla(const ProfesorFormScreen()),
                child: const Icon(Icons.add),
            ), 
         );
    }
}

class _SinProfesores extends StatelessWidget {
  const _SinProfesores();

  @override
  Widget build(BuildContext contex){
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.person_off, size: 48, color: AppColors.grisClaro),
          SizedBox(height: 12),
          Text("No hay profesores registrados",
          style: TextStyle(color: AppColors.grisMedio),
          ),
        ],
      ),
    );
  }
}

class _ProfesorCard extends StatelessWidget{
  const _ProfesorCard({
    required this.profesor,
    required this.onTap,
    required this.onDelete,
  });

  final Profesor profesor;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  String get _iniciales {

    final nombre = profesor.nombre.isNotEmpty ? profesor.nombre[0] : "";
    final apellido = profesor.apellido.isNotEmpty ? profesor.apellido[0] : "";
    return "$nombre$apellido".toUpperCase();
  }

  @override
  Widget build(BuildContext context){
    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: AppColors.grisSuave,
          child: Text(
            _iniciales,
            style: const TextStyle(
              color: AppColors.grisOscuro,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
        title: Text(
          "${profesor.nombre} ${profesor.apellido}",
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: AppColors.grisOscuro,
          ),
        ),
        subtitle: Text(
          "DNI: ${profesor.dni}",
          style: const TextStyle(fontSize: 12, color: AppColors.grisMedio),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                "${profesor.anosExperiencia} años",
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            IconButton(
              tooltip: "Eliminar profesor",
              icon: const Icon(
                Icons.delete_outline,
                color: AppColors.error,
                size: 20,
              ),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}