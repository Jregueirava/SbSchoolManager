import "package:flutter/material.dart";
import "../config/app_colors.dart";
import "../config/dias_semana.dart";
import "../models/horario.dart";
import "../services/alumno_service.dart";
import "../services/profesor_service.dart";
import "../services/clase_skate_service.dart";
import "../services/horario_service.dart";
import "../shared/widgets/stat_chip.dart";
import "../shared/widgets/menu_card.dart";
import "../shared/widgets/horario_hoy_card.dart";
import "alumnos/alumno_list_screen.dart";
import "profesores/profesor_list_screen.dart";
import "clases/clase_list_screen.dart";
import "materiales/material_list_screen.dart";
import "../core/utils/fecha_formato.dart";

class HomeScreen extends StatefulWidget{
  const HomeScreen({super.key});

  @override 
  State<HomeScreen> createState() => _HomeScreenState();
}
  class _HomeScreenState extends State<HomeScreen>{
    final _alumnoService = AlumnoService();
    final _profesorService = ProfesorService();
    final _claseService = ClaseSkateService();
    final _horarioService = HorarioService();

    int _totalAlumnos = 0;
    int _totalProfesores = 0;
    int _totalClases = 0;
    List<Horario> _horariosHoy =[];
    bool _cargando = true;
    bool _hayError = false;

    String get _diaHoy => DiasSemana.todos[DateTime.now().weekday - 1];

    String get _resumenHoy{
      final cantidad = _horariosHoy.length;
      final clases = cantidad == 1 ? "1 clase" : "$cantidad clases";

      return "Hoy es $_diaHoy · $clases";
    }
    @override
    void initState(){
      super.initState();
      _cargarDatos();
    }

    Future<void> _cargarDatos()async{
      try{
        // Las cuatro peticiones se lanzan a la vex y se espera a todas.
        final(alumnos, profesores, clases, horarios) = await(
          _alumnoService.obtenerTodos(),
          _profesorService.obtenerTodos(),
          _claseService.obtenerTodas(),
          _horarioService.obtenerTodos(),
        ).wait;

        final hoy = FechaFormato.paraApi(DateTime.now());
        final horariosDeHoy = horarios
            .where((horario) => horario.fecha == hoy)
            .toList()
          ..sort((a, b) => a.hora.compareTo(b.hora));
        
        if(!mounted) return;

        setState((){
          _totalAlumnos = alumnos.length;
          _totalProfesores = profesores.length;
          _totalClases = clases.length;
          _horariosHoy = horariosDeHoy;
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
      _cargarDatos();
    }

    // Abre una pantalla y, al volver, recarga los contadores del panel
    Future<void> _abrirPantalla(Widget pantalla) async {
      await Navigator.of(context).push(MaterialPageRoute(builder: (_) => pantalla),
      );

      if(!mounted) return;

      _cargarDatos();
    }

    void _onDestinoSeleccionado(int indice){
      final pantalla = switch (indice){
        1 => const AlumnoListScreen(),
        2 => const ClaseListScreen(),
        3 => const MaterialListScreen(),
        _ => null,
      };

      if(pantalla != null){
        _abrirPantalla(pantalla);
      }
    }


    @override
    Widget build (BuildContext context){
      return Scaffold(
        backgroundColor: AppColors.grisFondo,
        body: _buildBody(),
          bottomNavigationBar: _buildBottomNav(),
       );
    }

    Widget _buildBody(){
      if(_cargando){
        return const Center(child: CircularProgressIndicator());
      }

      if(_hayError){
        return _buildError();
      }

      return CustomScrollView(
        slivers: [
          _buildSliverAppBar(),
          SliverToBoxAdapter(child: _buildAccesoRapido()),
          SliverToBoxAdapter(child: _buildHoySection()),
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
            const Text(
              "No se pudieron cargar los datos",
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

    Widget _buildSliverAppBar(){
      return SliverAppBar(
        expandedHeight: 250,
        pinned: true,
        backgroundColor: AppColors.primary,
        flexibleSpace: FlexibleSpaceBar(
          background: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors:[
                  AppColors.primary,
                  AppColors.primaryLight,
                ],
              ),
            ),
            padding: const EdgeInsets.fromLTRB(20, 60, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children:[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children:[
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children:[
                  const Text(
                  "¡Bienvenido a!",
                  style: TextStyle(
                    color: AppColors.primarySoft,
                    fontSize: 14,
                  ),
                ),
                const Text(
                  "SbSchoolManager",
                  style: TextStyle(
                    color: AppColors.blanco,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                 _resumenHoy,
                  style: const TextStyle(
                    color: AppColors.blanco,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            CircleAvatar(
              backgroundColor: AppColors.blanco.withValues(alpha: 0.2),
              child: const Icon(
                Icons.notifications_outlined,
                color: AppColors.blanco,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        Row(
          children: [
            StatChip(valor: _totalAlumnos, label: "Alumnos"),
            const SizedBox(width: 8),
            StatChip(valor: _totalProfesores, label: "Profesores"),
            const SizedBox(width: 8),
            StatChip(valor: _totalClases, label: "Clases"),
          ],
        ),
        ],
          ),
        ),
        ),
      );
    }

    Widget _buildAccesoRapido(){
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
            children:[
              const Text(
                "ACCESO RÁPIDO",
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.grisMedio,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 10),
              MenuCard(
                icono: Icons.school,
                color: AppColors.primarySoft,
                titulo: "Alumnos",
                subtitulo: "Gestión completa",
                onTap: () => _abrirPantalla(const AlumnoListScreen()),
                ),
                MenuCard(
                  icono: Icons.person,
                  color: AppColors.grisSuave,
                  titulo: "Profesores",
                  subtitulo: "Equipo docente",
                  onTap: ()=> _abrirPantalla(const ProfesorListScreen()),
                ),
                MenuCard(
                  icono: Icons.skateboarding,
                  color: AppColors.primarySoft,
                  titulo: "Clases",
                  subtitulo: "Street Ramp Freestyle",
                  onTap: ()=> _abrirPantalla(const ClaseListScreen()),
                  ),
                  MenuCard(
                    icono: Icons.inventory_2,
                    color: AppColors.grisSuave,
                    titulo: "Material",
                    subtitulo: "Gestión de alquileres",
                    onTap: ()=> _abrirPantalla(const MaterialListScreen()),
           ),
         ],
        ),
      );
    }
    Widget _buildHoySection(){
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "CLASES DE HOY $_diaHoy".toUpperCase(),
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.grisMedio,
                letterSpacing: 1,
              ),
            ),
            const SizedBox (height: 10),
            if(_horariosHoy.isEmpty)
            _buildSinClases()
            else
            ..._horariosHoy.map((horario) => HorarioHoyCard(horario: horario)),
          ],
        ),
      );
    }

    Widget _buildSinClases(){
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.blanco,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_available, color: AppColors.grisClaro),
            SizedBox(width: 8),
            Text("No hay clases programadas hoy", 
            style: TextStyle(color: AppColors.grisMedio),
            ),
          ],
        ),
      );
    }

    Widget _buildBottomNav(){
      return NavigationBar(
        // Inicio siempre queda marcado: las demás pestañas abren su pantalla encima y, al volver atrás, se regresa aquí
        selectedIndex: 0,
        onDestinationSelected: _onDestinoSeleccionado,
        destinations: const[
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: "Inicio",
          ),
          NavigationDestination(
            icon: Icon(Icons.school_outlined),
            selectedIcon: Icon(Icons.school),
            label: "Alumnos",
          ),
          NavigationDestination(
            icon: Icon(Icons.skateboarding_outlined),
            selectedIcon: Icon(Icons.skateboarding),
            label: "Clases",
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: "Material",
          ),
        ],
      );
    }
}