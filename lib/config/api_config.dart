/// Configuración central de la API.
/// Cambia [channelId] por tu propio canal público de ThingSpeak si lo tienes
/// (por ejemplo, el de tu ESP32 + DHT11).
class ApiConfig {
  static const String baseUrl = 'https://api.thingspeak.com';

  /// Canal público "WeatherStation" de MathWorks (Natick, MA). No requiere API key.
  /// field3 = % Humedad, field4 = Temperatura (°F), field6 = Presión ("Hg)
  static const int channelId = 9999999;

  /// Número de lecturas a solicitar.
  static const int results = 30;

  /// Tiempo máximo de espera de la petición.
  static const Duration timeout = Duration(seconds: 10);

  static Uri feedsUri({int results = results}) => Uri.parse(
        '$baseUrl/channels/$channelId/feeds.json?results=$results',
      );
}