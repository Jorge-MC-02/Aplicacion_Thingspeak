// Modelos Dart que representan la respuesta JSON de ThingSpeak:
// {
//   "channel": { "id": 12397, "name": "WeatherStation", "field3": "% Humidity", ... },
//   "feeds":   [ { "created_at": "...", "entry_id": 1, "field3": "45.2", ... } ]
// }
// Convierte un valor del JSON (ThingSpeak manda números como String o null) a double.

double? _toDouble(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString().trim());
}

class Channel {
  final int id;
  final String name;
  final String description;
  final DateTime? updatedAt;

  Channel({
    required this.id,
    required this.name,
    required this.description,
    this.updatedAt,
  });

  factory Channel.fromJson(Map<String, dynamic> json) {
    return Channel(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? 'Sin nombre',
      description: json['description'] as String? ?? '',
      updatedAt: DateTime.tryParse(json['updated_at']?.toString() ?? ''),
    );
  }
}

class Lectura {
  final int entryId;
  final DateTime fecha;
  final double? humedad; // field3
  final double? temperaturaF; // field4
  final double? presion; // field6

  Lectura({
    required this.entryId,
    required this.fecha,
    this.humedad,
    this.temperaturaF,
    this.presion,
  });

  /// Temperatura convertida a °C.
  double? get temperaturaC =>
      temperaturaF == null ? null : (temperaturaF! - 32) * 5 / 9;

  factory Lectura.fromJson(Map<String, dynamic> json) {
    return Lectura(
      entryId: json['entry_id'] as int? ?? 0,
      fecha: DateTime.tryParse(json['created_at']?.toString() ?? '')?.toLocal() ??
          DateTime.now(),
      humedad: _toDouble(json['field3']),
      temperaturaF: _toDouble(json['field4']),
      presion: _toDouble(json['field6']),
    );
  }
}

class ChannelFeed {
  final Channel channel;
  final List<Lectura> lecturas;

  ChannelFeed({required this.channel, required this.lecturas});

  Lectura? get ultima => lecturas.isEmpty ? null : lecturas.last;

  factory ChannelFeed.fromJson(Map<String, dynamic> json) {
    final feeds = (json['feeds'] as List<dynamic>? ?? [])
        .map((e) => Lectura.fromJson(e as Map<String, dynamic>))
        .toList();
    return ChannelFeed(
      channel: Channel.fromJson(json['channel'] as Map<String, dynamic>? ?? {}),
      lecturas: feeds,
    );
  }
}
