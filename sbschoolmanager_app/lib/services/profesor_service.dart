import "../config/api_config.dart";
import "../core/network/http_client.dart";
import "../models/profesor.dart";

class ProfesorService {
  final _client = HttpClient();

  Future<List<Profesor>> obtenerTodos() async {
    final data = await _client.get(ApiConfig.profesores, noCache: true);
    return (data as List)
        .map((json) => Profesor.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Un profesor por su código. Necesita GET /api/profesores/{id}.
  Future<Profesor> obtenerPorId(int id) async {
    final data = await _client.get("${ApiConfig.profesores}/$id");
    return Profesor.fromJson(data as Map<String, dynamic>);
  }

  Future<Profesor> crear(Profesor profesor) async {
    final data = await _client.post(ApiConfig.profesores, profesor.toJson());
    return Profesor.fromJson(data as Map<String, dynamic>);
  }

  Future<void> eliminar(int id) async {
    await _client.delete("${ApiConfig.profesores}/$id");
  }
}