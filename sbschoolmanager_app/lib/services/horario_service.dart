import "../config/api_config.dart";
import "../core/network/http_client.dart";
import "../models/horario.dart";

class HorarioService {
  final _client = HttpClient();

  /// Todos los horarios de la escuela. GET /api/horarios
  Future<List<Horario>> obtenerTodos() async {
    final data = await _client.get(ApiConfig.horarios);
    return _aLista(data);
  }

  /// Los horarios de una clase. GET /api/horarios/clase/{codClase}
  Future<List<Horario>> obtenerPorClase(int codClase) async {
    final data = await _client.get("${ApiConfig.horarios}/clase/$codClase");
    return _aLista(data);
  }

  Future<Horario> crear(Horario horario) async {
    final data = await _client.post(ApiConfig.horarios, horario.toJson());
    return Horario.fromJson(data as Map<String, dynamic>);
  }

  Future<void> eliminar(int id) async {
    await _client.delete("${ApiConfig.horarios}/$id");
  }

  List<Horario> _aLista(dynamic data) {
    return (data as List)
        .map((json) => Horario.fromJson(json as Map<String, dynamic>))
        .toList();
  }
}