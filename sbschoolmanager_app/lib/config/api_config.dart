
import "package:flutter/foundation.dart";

/// Direcciones del backend, según la plataforma donde se ejecute la app.
class ApiConfig {
  const ApiConfig._();

  static const int _puerto = 8080;

  /// En el emulador de Android, `10.0.2.2` es el ordenador que lo ejecuta.
  /// En Chrome, Windows y el resto, basta con `localhost`.
  static String get _host {
    final esAndroid = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    return esAndroid ? "10.0.2.2" : "localhost";
  }

  static String get baseUrl => "http://$_host:$_puerto/api";

  static String get alumnos => "$baseUrl/alumnos";
  static String get profesores => "$baseUrl/profesores";
  static String get clases => "$baseUrl/clases";
  static String get horarios => "$baseUrl/horarios";
  static String get grupos => "$baseUrl/grupos";
  static String get materiales => "$baseUrl/materiales";
  static String get alquileres => "$baseUrl/alquileres";
  static String get materias => "$baseUrl/materias";
  static String get contrataciones => "$baseUrl/contrataciones";

}