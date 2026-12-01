import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "../../config/app_colors.dart";
import "../../models/alumno.dart";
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
  
  final _formKey = GlobalKey<FormState>();
  final _service = AlumnoService();

  late final TextEditingController _nombreCtrl;
  late final TextEditingController _apellidoCtrl;
  late final TextEditingController _dniCtrl;
  late final TextEditingController _edadCtrl;
  late final TextEditingController _datosPadresCtrl;

  bool get _esEdicion => widget.alumno != null;

  @override
  void initState(){
    super.initState();
   final alumno = widget.alumno;
   _nombreCtrl = TextEditingController(text: alumno?.nombre);
   _apellidoCtrl = TextEditingController(text: alumno?.apellido);
   _dniCtrl = TextEditingController(text: alumno?.dni);
   _edadCtrl = TextEditingController(text: alumno?.edad.toString());
   _datosPadresCtrl = TextEditingController(text: alumno?.datosPadres);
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

  Future<void> _guardar() async{
    if(!_formKey.currentState!.validate()) return;

    final datosPadres = _datosPadresCtrl.text.trim();

    final alumno = Alumno(
      codAlumno: widget.alumno?.codAlumno,
      nombre: _nombreCtrl.text.trim(),
      apellido: _apellidoCtrl.text.trim(),
      dni: _dniCtrl.text.trim(),
      edad: int.parse(_edadCtrl.text.trim()),
      datosPadres: datosPadres.isEmpty ? null : datosPadres,
    );

   await ejecutarConManejo(()async{
    if(_esEdicion){
      await _service.actualizar(alumno);
    }else{
      await _service.crear(alumno);
    }
   },
   mensajeExito: _esEdicion ? "Alumno actualizado correctamente" : "Alumno creado correctamente", 
   );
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
                      TextFormField(
                        controller: _datosPadresCtrl,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          labelText: "Datos de los padres(opcional)",
                          prefixIcon: Icon(Icons.family_restroom_outlined),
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