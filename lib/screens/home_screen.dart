import 'package:flutter/material.dart';

import '../models/channel_feed.dart';
import '../services/api_exception.dart';
import '../services/thingspeak_service.dart';
import '../widgets/grafica_temperatura.dart';
import '../widgets/tarjeta_dato.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _service = ThingSpeakService();
  late Future<ChannelFeed> _futureFeed;

  @override
  void initState() {
    super.initState();
    // El Future se crea UNA vez aquí (no en build) para no repetir la petición.
    _futureFeed = _cargar();
  }

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }

  Future<ChannelFeed> _cargar() async {
    try {
      return await _service.obtenerFeed();
    } on ApiException catch (e) {
      _mostrarSnackBar(e.mensaje);
      rethrow; // FutureBuilder recibe el error y muestra la vista de error.
    }
  }

  void _recargar() {
    final nuevoFuture = _cargar();
    setState(() {
      _futureFeed = nuevoFuture;
    }); 
  }

  void _mostrarSnackBar(String mensaje) {
    // Se agenda tras el frame actual para no llamar al ScaffoldMessenger durante build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text(mensaje),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: 'Reintentar',
            textColor: Colors.white,
            onPressed: _recargar,
          ),
        ));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Estación Meteorológica'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _recargar),
        ],
      ),
      body: FutureBuilder<ChannelFeed>(
        future: _futureFeed,
        builder: (context, snapshot) {
          // 1) Cargando
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const _VistaCargando();
          }
          // 2) Error
          if (snapshot.hasError) {
            final error = snapshot.error;
            final tipo = error is ApiException ? error.tipo : ApiErrorType.desconocido;
            return _VistaError(
              mensaje: error.toString(),
              tipo: tipo,
              onReintentar: _recargar,
            );
          }
          // 3) Éxito
          final feed = snapshot.data!;
          return RefreshIndicator(
            onRefresh: () async {
              _recargar();
              await _futureFeed.catchError((_) => feed);
            },
            child: _VistaDatos(feed: feed),
          );
        },
      ),
    );
  }
}

class _VistaCargando extends StatelessWidget {
  const _VistaCargando();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 56,
            height: 56,
            child: CircularProgressIndicator(strokeWidth: 5),
          ),
          SizedBox(height: 20),
          Text('Consultando ThingSpeak...'),
        ],
      ),
    );
  }
}

class _VistaError extends StatelessWidget {
  final String mensaje;
  final ApiErrorType tipo;
  final VoidCallback onReintentar;

  const _VistaError({
    required this.mensaje,
    required this.tipo,
    required this.onReintentar,
  });

  IconData get _icono => switch (tipo) {
        ApiErrorType.sinInternet => Icons.wifi_off,
        ApiErrorType.timeout => Icons.timer_off,
        ApiErrorType.servidor => Icons.cloud_off,
        ApiErrorType.noEncontrado => Icons.search_off,
        _ => Icons.error_outline,
      };

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_icono, size: 80, color: Colors.red.shade400),
            const SizedBox(height: 16),
            Text(mensaje, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onReintentar,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}

class _VistaDatos extends StatelessWidget {
  final ChannelFeed feed;

  const _VistaDatos({required this.feed});

  String _fmt(double? v, String unidad) =>
      v == null ? '--' : '${v.toStringAsFixed(1)} $unidad';

  @override
  Widget build(BuildContext context) {
    final ultima = feed.ultima;
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        Text(feed.channel.name, style: textTheme.headlineSmall),
        if (ultima != null)
          Text('Última lectura: ${ultima.fecha.toString().substring(0, 16)}',
              style: textTheme.bodySmall),
        const SizedBox(height: 16),
        Row(
          children: [
            TarjetaDato(
                icono: Icons.thermostat,
                titulo: 'Temperatura',
                valor: _fmt(ultima?.temperaturaC, '°C')),
            TarjetaDato(
                icono: Icons.water_drop,
                titulo: 'Humedad',
                valor: _fmt(ultima?.humedad, '%')),
            TarjetaDato(
                icono: Icons.speed,
                titulo: 'Presión',
                valor: _fmt(ultima?.presion, 'inHg')),
          ],
        ),
        const SizedBox(height: 24),
        Text('Temperatura (últimas ${feed.lecturas.length} lecturas)',
            style: textTheme.titleMedium),
        const SizedBox(height: 12),
        SizedBox(height: 220, child: GraficaTemperatura(lecturas: feed.lecturas)),
        const SizedBox(height: 24),
        Text('Historial', style: textTheme.titleMedium),
        ...feed.lecturas.reversed.take(10).map((l) => ListTile(
              dense: true,
              leading: const Icon(Icons.schedule),
              title: Text(l.fecha.toString().substring(0, 16)),
              trailing: Text(
                  '${_fmt(l.temperaturaC, '°C')}  ·  ${_fmt(l.humedad, '%')}'),
            )),
      ],
    );
  }
}
