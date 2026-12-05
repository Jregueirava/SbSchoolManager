import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "../../config/app_colors.dart";
import "../../models/alumno.dart";
import "../../models/grupo.dart";
import "../../services/grupo_service.dart";
import "../../services/alumno_service.dart";
import "../../core/widgets/error_handler_mixin.dart";

class AlumnoFormScreen extends StatefulWidget{
  const AlumnoFormScreen({super.key, this.alumno});

  final Alumno? alumno;

  @override
  State<AlumnoFormScreen> createState()=> _AlumnoFormScreenState();
}

class _AlumnoFormScreenState extends State<AlumnoFormScreen> with ErrorHandlerMixin{
  static final _dniPattern = RegExp(r"^[0-9XYZxyz][0-9]{7}[A-Za-z]$");
  static const _edadMayoria = 18;
  static const _niveles = ["Principiante", "Intermedio", "Avanzado"];
  
  final _formKey = GlobalKey<FormState>();
  final _service = AlumnoService();
  final _grupoService = GrupoService();

  late final TextEditingController _nombreCtrl;
  late final TextEditingController _apellidoCtrl;
  late final TextEditingController _dniCtrl;
  late final TextEditingController _edadCtrl;
  late final TextEditingController _datosPadresCtrl;

  bool get _esEdicion => widget.alumno != null;
  String? _nivel;
  bool _esMayorDeEdad = false;
  Grupo? _grupoActual;
  bool  _nivelEditable = true;
  String? _avisoNivel;


  @override
  void initState(){
    super.initState();
   final alumno = widget.alumno;
   _nombreCtrl = TextEditingController(text: alumno?.nombre);
   _apellidoCtrl = TextEditingController(text: alumno?.apellido);
   _dniCtrl = TextEditingController(text: alumno?.dni);
   _edadCtrl = TextEditingController(text: alumno?.edad.toString());
   _datosPadresCtrl = TextEditingController(text: alumno?.datosPadres);

   final edad = alumno?.edad;
   _esMayorDeEdad = edad != null && edad >= _edadMayoria;
   _edadCtrl.addListener(_alCambiarEdad);

   if(_esEdicion){
    _nivelEditable = false;
    _avisoNivel = "Cargando nivel actual...";
    _cargarNivelActual();
   }
  }

  @override
  void dispose(){
    _nombreCtrl.dispose();
    _apellidoCtrl.dispose();
    _dniCtrl.dispose();
    _edadCtrl.dispose();
    _datosPadresCtrl.dispose();
    super.dispose();
  }

  void _alCambiarEdad(){
    final edad = int.tryParse(_edadCtrl.text.trim());
    final esMayor = edad != null && edad >= _edadMayoria;

    if(esMayor == _esMayorDeEdad) return;

    setState(() {
      _esMayorDeEdad = esMayor;
      if(esMayor) _datosPadresCtrl.clear();
    });
  }

  Future<void> _cargarNivelActual() async {
    final codAlumno = widget.alumno?.codAlumno;
    if(codAlumno == null) return;

    try{
      final grupos = await _grupoService.obtenerPorAlumno(codAlumno);
      if(!mounted)return;

      setState(() {
        if(grupos.length > 1){
         _avisoNivel = "Tienes varios grupos. Gestiónalos desde la sección Grupos.";
         return; 
        }

        _grupoActual = grupos.isEmpty ? null : grupos.first;
        _nivel = _grupoActual?.nivel;
        _nivelEditable = true;
        _avisoNivel = null;
      });
    } catch (_){
      if(!mounted) return;
      setState(() => _avisoNivel = "No se pudo cargar el nivel actual.");
    }
  }

  Future<void> _guardar() async{
    if(!_formKey.currentState!.validate()) return;

    final datosPadres = _datosPadresCtrl.text.trim();

    final alumno = Alumno(
      codAlumno: widget.alumno?.codAlumno,
      nombre: _nombreCtrl.text.trim(),
      apellido: _apellidoCtrl.text.trim(),
      dni: _dniCtrl.text.trim(),
      edad: int.parse(_edadCtrl.text.trim()),
      datosPadres: _esMayorDeEdad || datosPadres.isEmpty ? null : datosPadres,
    );

   await ejecutarConManejo(()async{
    if(_esEdicion){
      await _service.actualizar(alumno);
      await _actualizarNivel(alumno);
      return;
    }

    final nivel  = _nivel;
    if(nivel == null) return;

    final alumnoCreado = await _service.crear(alumno);
    await _grupoService.crear(Grupo(alumno: alumnoCreado, nivel: nivel));
   },
   mensajeExito: _esEdicion ? "Alumno actualizado correctamente" : "Alumno creado correctamente", 
   );
  }

  Future<void> _actualizarNivel(Alumno alumno) async{
    final nivel = _nivel;
    if(!_nivelEditable || nivel  == null) return;

    final grupoActual = _grupoActual;
    if(grupoActual?.nivel == nivel) return;

    await _grupoService.crear(Grupo(alumno: alumno, nivel: nivel));

    final codGrupoAnterior = grupoActual?.codGrupo;
    if(codGrupoAnterior != null){
      await _grupoService.eliminar(codGrupoAnterior);
    }
  }
  
  String? _validarObligatorio(String? value){
    if(value == null || value.trim().isEmpty){
      return "Campo obligatorio";
    }
    return null;
  }

  String? _validarDni(String? value){
    final error = _validarObligatorio(value);
    if(error != null) return error;

    if(!_dniPattern.hasMatch(value!.trim())){
      return "Formato no válido (Ej. 12345678A)";
    }
    return null;
  }

  String? _validarEdad(String? value){
    final error = _validarObligatorio(value);
    if(error != null) return error;

    final edad = int.tryParse(value!.trim());
    if(edad == null || edad < 1 || edad > 120){
      return "Introduce una edad válida";
    }
    return null;
  }

  @override
  Widget build (BuildContext context){
    return Scaffold(
      backgroundColor: AppColors.grisFondo,
      appBar: AppBar(
        title: Text(_esEdicion ? "Editar alumno" : "Nuevo alumno"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key:_formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children:[
              //Avatar
              Center(
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: const BoxDecoration(
                    color: AppColors.primarySoft,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.person,
                    size: 40,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "DATOS PERSONALES",
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.grisMedio,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _nombreCtrl,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: "Nombre",
                          prefixIcon: Icon(Icons.percent_outlined),
                        ),
                        validator: _validarObligatorio,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _apellidoCtrl,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: "Apellido",
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        validator: _validarObligatorio,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _dniCtrl,
                          textCapitalization: TextCapitalization.characters,
                          maxLength: 9,
                          decoration: const InputDecoration(
                            labelText: "DNI",
                            prefixIcon: Icon(Icons.badge_outlined),
                        ),
                        validator: _validarDni,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _edadCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters:[FilteringTextInputFormatter.digitsOnly],
                        decoration: const InputDecoration(
                          labelText: "Edad",
                          prefixIcon: Icon(Icons.cake_outlined),
                        ),
                        validator: _validarEdad,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        key: ValueKey(_nivelEditable),
                        initialValue: _nivel,
                        decoration: InputDecoration(
                          labelText: "Nivel",
                          prefixIcon: const Icon(Icons.stairs_outlined),
                          helperText: _avisoNivel,
                        ),
                        items: _niveles.map(
                          (nivel) => DropdownMenuItem<String>(
                            value: nivel,
                            child: Text(nivel),
                          ),
                        ).toList(),
                        onChanged: _nivelEditable ? (valor) => setState(() => _nivel = valor) : null,
                        validator: (valor) => _nivelEditable && valor == null ? "Seleciona un nivel" : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _datosPadresCtrl,
                        enabled: ! _esMayorDeEdad,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: InputDecoration(
                          labelText: "Datos de los padres(opcional)",
                          prefixIcon: const Icon(Icons.family_restroom_outlined),
                          helperText: _esMayorDeEdad ? "No aplica a mayores de edad" : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: guardando ? null : _guardar,
                child: guardando
                  ?const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                  : Text(
                    _esEdicion ? "Guardar cambios" : "Crear alumno"
                  ),
              ),
            ],
          ),
        ),
      ),
    );
  }

}