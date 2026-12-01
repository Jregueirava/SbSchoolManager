import "../config/api_config.dart";
import "../core/network/http_client.dart";
import "../models/clase_skate.dart";

class ClaseSkateService {
  final _client = HttpClient();

  Future<List<ClaseSkate>> obtenerTodas() async {
    final data = await _client.get(ApiConfig.clases);
    return (data as List)
        .map((json) => ClaseSkate.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<ClaseSkate> crear(ClaseSkate clase) async {
    final data = await _client.post(ApiConfig.clases, clase.toJson());
    return ClaseSkate.fromJson(data as Map<String, dynamic>);
  }

  Future<ClaseSkate> actualizar(ClaseSkate clase) async {
    final data = await _client.put(
      "${ApiConfig.clases}/${clase.codClaseSkate}",
      clase.toJson(),
    );
    return ClaseSkate.fromJson(data as Map<String, dynamic>);
  }

  Future<void> eliminar(int id) async {
    await _client.delete("${ApiConfig.clases}/$id");
  }
}