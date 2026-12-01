import "../config/api_config.dart";
import "../core/network/http_client.dart";
import "../models/alumno.dart";

class AlumnoService {
  final _client = HttpClient();

  /// Todos los alumnos. GET /api/alumnos
  Future<List<Alumno>> obtenerTodos() async {
    final data = await _client.get(ApiConfig.alumnos);
    return (data as List)
        .map((json) => Alumno.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Crea un alumno. POST /api/alumnos
  Future<Alumno> crear(Alumno alumno) async {
    final data = await _client.post(ApiConfig.alumnos, alumno.toJson());
    return Alumno.fromJson(data as Map<String, dynamic>);
  }

  /// Actualiza un alumno. PUT /api/alumnos/{id}
  Future<Alumno> actualizar(Alumno alumno) async {
    final data = await _client.put(
      "${ApiConfig.alumnos}/${alumno.codAlumno}",
      alumno.toJson(),
    );
    return Alumno.fromJson(data as Map<String, dynamic>);
  }

  /// Elimina un alumno. DELETE /api/alumnos/{id}
  Future<void> eliminar(int id) async {
    await _client.delete("${ApiConfig.alumnos}/$id");
  }
}