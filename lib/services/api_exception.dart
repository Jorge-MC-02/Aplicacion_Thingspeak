/// Excepción propia para traducir errores técnicos a mensajes claros para el usuario.
enum ApiErrorType { sinInternet, timeout, noEncontrado, servidor, formato, desconocido }

class ApiException implements Exception {
  final ApiErrorType tipo;
  final String mensaje;
  final int? statusCode;

  ApiException(this.tipo, this.mensaje, {this.statusCode});

  @override
  String toString() => mensaje;
}
