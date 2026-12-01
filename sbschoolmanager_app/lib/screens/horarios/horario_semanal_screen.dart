import "package:flutter/material.dart";
import "../../config/app_colors.dart";
import "../../config/dias_semana.dart";
import "../../models/horario.dart";
import "../../services/horario_service.dart";

class HorarioSemanalScreen extends StatefulWidget {
  const HorarioSemanalScreen({super.key});

  @override
  State<HorarioSemanalScreen> createState() =>
      _HorarioSemanalScreenState();
}

class _HorarioSemanalScreenState extends State<HorarioSemanalScreen> {
 
  static const _diasCortos = ["L", "M", "X", "J", "V", "S", "D"];

  // Colores de acento para cada clase — dentro de la paleta
  static const _coloresAcento = [
    AppColors.primary,
    AppColors.primaryLight,
    AppColors.principiante,
    AppColors.avanzado,
    AppColors.grisOscuro,
    AppColors.grisMedio,
  ];

  final _service = HorarioService();
  List<Horario> _todos = [];
  bool _cargando = true;
  bool _hayError = false;
  int _diaSeleccionado = DateTime.now().weekday - 1;

  @override
  void initState() {
    super.initState();
    _cargarHorarios();
  }

  Future<void> _cargarHorarios() async {
    try{
      final lista = await _service.obtenerTodos();
      if(!mounted) return;
      setState(() {
        _todos = lista;
        _hayError = false;
        _cargando = false;
      });
    } catch(_){
      if(!mounted) return;
      setState((){
        _hayError = true;
        _cargando = false;
      });
    }

  }

  void _reintentar(){
    setState(() => _cargando = true);
    _cargarHorarios();
  }

  List<Horario> get _horariosDia {
    final dia = DiasSemana.todos[_diaSeleccionado];
    return _todos.where((horario) => horario.dia == dia).toList()
      ..sort((a, b) => a.hora.compareTo(b.hora));
  }

  Color _colorParaClase(String tipo) {
    final suma = tipo.codeUnits.fold<int>(0, (total, unidad) => total + unidad);
    return _coloresAcento[suma % _coloresAcento.length];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.grisFondo,
      appBar: AppBar(title: const Text("Horario semanal")),
      body: _buildBody(),
    );
  }

  Widget _buildBody(){
    if(_cargando){
      return const Center(child: CircularProgressIndicator());
    }

    if(_hayError){
      return _buildError();
    }

    return Column(
      children: [
        _buildTiraDias(),
        Expanded(child: _buildLista()),
      ],
    );
  }

  Widget _buildError(){
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.cloud_off, size: 48, color: AppColors.grisClaro),
          const SizedBox(height: 12),
          const Text("No se pudieron cargar los horarios",
          style: TextStyle(color: AppColors.grisMedio),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _reintentar,
            style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text("Reintentar"),
          ),
        ],
      ),
    );
  }

  Widget _buildTiraDias() {
    final hoy = DateTime.now();
    // Lunes de esta semana. "DateTime" ajusta solo los días que se salen del mes.
    final lunes = DateTime(hoy.year, hoy.month, hoy.day - (hoy.weekday - 1));
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primaryLight],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
      child: Row(
        children: List.generate(7, (i) {
          final sel    = i == _diaSeleccionado;
          final diaNum = DateTime(lunes.year, lunes.month, lunes.day + i).day;

          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _diaSeleccionado = i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 2),
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: sel
                      ? AppColors.blanco
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Text(
                      _diasCortos[i],
                      style: TextStyle(
                        color: sel
                            ? AppColors.primary
                            : AppColors.primarySoft,
                        fontSize:   11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "$diaNum",
                      style: TextStyle(
                        color: sel
                            ? AppColors.primary
                            : AppColors.blanco,
                        fontSize:   16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildLista() {
    final horarios = _horariosDia;
    if (horarios.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.event_busy,
                size: 64, color: AppColors.grisClaro),
            const SizedBox(height: 12),
            Text(
              "No hay clases el ${DiasSemana.todos[_diaSeleccionado]}",
              style: const TextStyle(
                color:   AppColors.grisMedio,
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: horarios.length,
      itemBuilder: (_, i) {
        final horario = horarios[i];
        return _HorarioCard(
          horario: horario,
          color: _colorParaClase(horario.claseSkate.tipoClase),
        );
      },
    );
  }
}

class _HorarioCard extends StatelessWidget {
  const _HorarioCard({required this.horario, required this.color});

  final Horario horario;
  final Color color;

  String get _horaCorta{
    final hora = horario.hora;
    return hora.length >= 5 ? hora.substring(0, 5) : hora;
  }

  @override
  Widget build(BuildContext context) {
    final clase = horario.claseSkate;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),

      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          children: [
            Container(width: 5, color: color),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.schedule, color: color),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            clase.tipoClase,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: AppColors.grisOscuro,
                            ),
                          ),
                          Text(
                            "Prof. ${clase.profesor.nombre} "
                            "${clase.profesor.apellido}",
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.grisMedio,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        _horaCorta,
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}