import "package:flutter/material.dart";
import "../../config/app_colors.dart";
import "../../core/utils/fecha_formato.dart";
import "../../models/alquilar.dart";
import "../../models/alumno.dart";
import "../../services/alquilar_service.dart";
import "alquilar_form_screen.dart";

class InformeAlquilerScreen extends StatefulWidget {
  const InformeAlquilerScreen({super.key, required this.alumno});

  final Alumno alumno;

  @override
  State<InformeAlquilerScreen> createState() => _InformeAlquilerScreenState();
}

class _InformeAlquilerScreenState extends State<InformeAlquilerScreen>{
  final _alquilarService = AlquilarService();
  late Future<List<Alquilar>> _alquileresFuture;

  @override
  void initState(){
    super.initState();
    _alquileresFuture = _loadAlquileres();
  }

  // Cargar los alquileres del alumno, del más reciente al más antiguo
  Future<List<Alquilar>> _loadAlquileres() async{
    final alquileres = await _alquilarService.obtenerPorAlumno(
      widget.alumno.codAlumno!,
    );
    alquileres.sort((a, b) => b.inicio.compareTo(a.inicio));
    return alquileres;
  }

  void _reload() {
    setState((){
      _alquileresFuture = _loadAlquileres();
    });
  }

  Future<void> _openForm() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AlquilarFormScreen(alumno: widget.alumno),
      ),
    );

    if(created == true){
      _reload();
    }
  }

  @override
  Widget build(BuildContext context){
    return Scaffold(
      backgroundColor: AppColors.grisFondo,
      appBar: AppBar(
        title: Text("Alquileres de ${widget.alumno.nombre}"),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.blanco,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openForm,
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.blanco,
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<Alquilar>>(
        future: _alquileresFuture,
        builder: (context, snapshot){
          if(snapshot.connectionState == ConnectionState.waiting){
            return const Center(child: CircularProgressIndicator());
          }

          if(snapshot.hasError){
            return const Center(
              child: Text(
                "Error al cargar los alquileres",
                style: TextStyle(color: AppColors.grisMedio),
              ),
            );
          }

          final alquileres = snapshot.data ?? [];

          if(alquileres.isEmpty){
            return const Center(
              child: Text(
                "Este alumno no tiene alquileres todavía",
                style: TextStyle(color: AppColors.grisMedio),
              ),
            );
          }

          return ListView(
            children: [
              _ResumenAlquileres(alquileres: alquileres),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    for(final alquilar in alquileres) ...[
                      _AlquilerCard(alquilar: alquilar),
                      const SizedBox(height: 8),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// Convierte fecha en medianoche UTC para comparar días sin problemas de horario con cambio de hora
DateTime _soloFecha(DateTime fecha){
  return DateTime.utc(fecha.year, fecha.month, fecha.day);
}

// Cálculos de fechas y estado de un alquiler, solo para esta screen
extension _AlquilarInforme on Alquilar {
  DateTime get inicio => _soloFecha(DateTime.parse(fechaInicio));
  DateTime get fin => _soloFecha(DateTime.parse(fechaFin));

  int get dias => fin.difference(inicio).inDays;

  // El alquiler está activo mientras no llegue a la fecha de fin
  bool get estaActivo => !fin.isBefore(_soloFecha(DateTime.now()));
}

class _ResumenAlquileres extends StatelessWidget {
  const _ResumenAlquileres({required this.alquileres});

  final List<Alquilar> alquileres;

  @override
  Widget build(BuildContext context){
    final activos = alquileres.where((alquilar) => alquilar.estaActivo).length;
    final importeTotal = alquileres.fold<double>(0, (total, alquilar) => total + alquilar.material.precio,);
    
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primaryLight],
        ),
      ),
      child: Row(
        children: [
          _Dato(valor: "${alquileres.length}", 
          etiqueta: "Alquileres"),
          _Dato(valor: "$activos", etiqueta: "Activos"),
          _Dato(valor: "${importeTotal.toStringAsFixed(2)} €",
          etiqueta: "Importe total",
          ),
        ],
        ),
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato({required this.valor, required this.etiqueta});

  final String valor;
  final String etiqueta;

  @override
  Widget build(BuildContext context){
    return Expanded(
      child: Column(
        children: [
          Text(
            valor,
            style: const TextStyle(
              color: AppColors.blanco,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            etiqueta,
            style: const TextStyle(color: AppColors.primarySoft, fontSize: 12),
          ),
        ],
        ),
    );
  }
}

class _AlquilerCard extends StatelessWidget {
  const _AlquilerCard({required this.alquilar});

  final Alquilar alquilar;

  @override
  Widget build(BuildContext context){
    final material = alquilar.material;
    final dias = alquilar.dias;

    return Card(
      margin: EdgeInsets.zero,
      color: AppColors.blanco,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            const CircleAvatar(
              backgroundColor: AppColors.primarySoft,
              child: Icon(Icons.inventory_2_outlined,
              color: AppColors.primary),
            ),
              const SizedBox(width: 12),
              Expanded(child: Icon(Icons.inventory_2_outlined,
              color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      material.tipoMaterial,
                      style: const TextStyle(
                        color: AppColors.grisOscuro,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "${FechaFormato.paraPantalla(alquilar.inicio)} ->"
                      "${FechaFormato.paraPantalla(alquilar.fin)} · "
                      "${dias == 1 ? "1 día" : "$dias días"}",
                      style: const TextStyle(
                        color: AppColors.grisMedio,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "${material.precio.toStringAsFixed(2)} €",
                    style: const TextStyle(
                      color: AppColors.grisOscuro,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  _EstadoBadge(activo: alquilar.estaActivo),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _EstadoBadge extends StatelessWidget {
  const _EstadoBadge({required this.activo});

  final bool activo;

  @override
  Widget build(BuildContext context){
    final color = activo ? AppColors.exito : AppColors.grisMedio;
    final fondo = activo ? AppColors.exitoSuave : AppColors.grisSuave;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        activo ? "Activo" : "Finalizado",
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
