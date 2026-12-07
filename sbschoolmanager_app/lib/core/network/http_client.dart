
import "dart:async";
import "dart:convert";
import "dart:io" show SocketException;
import "package:http/http.dart" as http;
import "../errors/app_exception.dart";

class HttpClient {
  //Tiempo max espera para respuesta del servidor
  static const Duration _timeout = Duration(seconds: 10);

  //Cabeceras comunes a todas las peticiones
  static const Map<String, String> _headers={
    "Content-Type": "application/json",
    "Accept": "application/json",
  };

  //GET
  Future<dynamic>get(String url, {bool noCache =false})async{
  final headers = {
    ..._headers,
    if(noCache) "Cache-Control" : "no-cache",
  };
  
  final response = await _enviar(
      () => http.get(Uri.parse(url), headers: headers),
    );
    return _procesarRespuesta(response);

  }

  //POST
  Future<dynamic> post(String url, Map<String, dynamic>body)async{
  final response = await _enviar(
      () => http.post(
        Uri.parse(url),
        headers: _headers,
        body: jsonEncode(body),
      ),
    );
    return _procesarRespuesta(response);

  }

  //PUT
  Future<dynamic> put(String url, Map<String, dynamic>body) async{
  final response = await _enviar(
      () => http.put(
        Uri.parse(url),
        headers: _headers,
        body: jsonEncode(body),
      ),
    );
    return _procesarRespuesta(response);

  }

  //DELETE
  Future<void> delete(String url) async{
  final response = await _enviar(
      () => http.delete(Uri.parse(url), headers: _headers),
    );

    if (response.statusCode != 204) {
      _procesarRespuesta(response);
    }

  }

  // Lanza la petición y convierte los fallos de conexión en NeteorkException
    Future<http.Response> _enviar(Future<http.Response> Function() peticion,) async {
    try {
      return await peticion().timeout(_timeout);
    } on SocketException {
      throw const NetworkException();
    } on TimeoutException {
      throw const NetworkException();
    } on http.ClientException {
      throw const NetworkException();
    }
  }

  //Procesado de la respuesta y lanzmiento de error según código HTTP

  dynamic _procesarRespuesta(http.Response response){
    switch(response.statusCode){
      case 200:
      case 201:
      return jsonDecode(utf8.decode(response.bodyBytes));
      case 400: 
      throw ValidationException(_extraerDetalle(response));
      case 404:
      throw const NotFoundException("recurso no encontrado");
      case 500:
      default:
      throw ServerException(response.statusCode);
    }
  }

  // Saca un texto legible de un error 400: el campo message si el servidor lo envía, o el propio texto si no es JSON
    String _extraerDetalle(http.Response response) {
    const sinDetalle = "revisa los campos";
    final texto = utf8.decode(response.bodyBytes).trim();

    try {
      final json = jsonDecode(texto);
      final mensaje = json is Map ? json["message"] : null;
      return mensaje is String && mensaje.isNotEmpty ? mensaje : sinDetalle;
    } on FormatException {
      return texto.isEmpty ? sinDetalle : texto;
    }
  }

}
