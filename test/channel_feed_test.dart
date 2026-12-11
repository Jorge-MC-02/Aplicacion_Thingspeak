import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:clima_thingspeak/models/channel_feed.dart';

void main() {
  test('Parsea correctamente el JSON de ThingSpeak', () {
    const body = '''
    {
      "channel": {"id": 12397, "name": "WeatherStation", "description": "Natick"},
      "feeds": [
        {"created_at": "2026-11-27T10:00:00Z", "entry_id": 1,
         "field3": "50.0", "field4": "68.0", "field6": "29.9"},
        {"created_at": "2026-11-27T10:01:00Z", "entry_id": 2,
         "field3": null, "field4": "x", "field6": null}
      ]
    }''';

    final feed = ChannelFeed.fromJson(jsonDecode(body));

    expect(feed.channel.id, 12397);
    expect(feed.lecturas.length, 2);
    expect(feed.lecturas.first.temperaturaC, closeTo(20.0, 0.01));
    expect(feed.lecturas.first.humedad, 50.0);
    // Valores nulos o inválidos no rompen el parseo
    expect(feed.lecturas.last.temperaturaF, isNull);
    expect(feed.lecturas.last.humedad, isNull);
  });
}