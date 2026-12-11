import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/channel_feed.dart';
import 'api_exception.dart';

/// Función de nivel superior: se ejecuta en otro Isolate con compute()
/// para que el parseo del JSON no bloquee el hilo de la UI.
ChannelFeed _parsearFeed(String body) {
  final Map<String, dynamic> json = jsonDecode(body) as Map<String, dynamic>;
  return ChannelFeed.fromJson(json);
}

class ThingSpeakService {
  final http.Client _client;

  ThingSpeakService({http.Client? client}) : _client = client ?? http.Client();

  /// Obtiene las últimas lecturas del canal de forma asíncrona.
  Future<ChannelFeed> obtenerFeed({int results = ApiConfig.results}) async {
    try {
      final response = await _client
          .get(ApiConfig.feedsUri(results: results))
          .timeout(ApiConfig.timeout);

      switch (response.statusCode) {
        case 200:
          // ThingSpeak devuelve "-1" cuando el canal no existe o es privado.
          if (response.body.trim() == '-1') {
            throw ApiException(ApiErrorType.noEncontrado,
                'El canal no existe o no es público.');
          }
          // Parseo en segundo plano (Isolate).
          return await compute(_parsearFeed, response.body);
        case 404:
          throw ApiException(ApiErrorType.noEncontrado,
              'Recurso no encontrado (404). Revisa el ID del canal.',
              statusCode: 404);
        default:
          if (response.statusCode >= 500) {
            throw ApiException(ApiErrorType.servidor,
                'El servidor no responde (${response.statusCode}). Intenta más tarde.',
                statusCode: response.statusCode);
          }
          throw ApiException(ApiErrorType.desconocido,
              'Error inesperado (${response.statusCode}).',
              statusCode: response.statusCode);
      }
    } on SocketException {
      throw ApiException(
          ApiErrorType.sinInternet, 'Sin conexión a internet. Revisa tu red.');
    } on TimeoutException {
      throw ApiException(ApiErrorType.timeout,
          'La solicitud tardó demasiado (timeout). Intenta de nuevo.');
    } on http.ClientException {
      throw ApiException(
          ApiErrorType.sinInternet, 'No se pudo conectar con el servidor.');
    } on FormatException {
      throw ApiException(
          ApiErrorType.formato, 'La respuesta del servidor no es un JSON válido.');
    }
  }

  void dispose() => _client.close();
}
