import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../models/channel_feed.dart';

/// Gráfica de línea con la temperatura (°C) de las últimas lecturas.
class GraficaTemperatura extends StatelessWidget {
  final List<Lectura> lecturas;

  const GraficaTemperatura({super.key, required this.lecturas});

  @override
  Widget build(BuildContext context) {
    final datos = lecturas.where((l) => l.temperaturaC != null).toList();
    if (datos.isEmpty) {
      return const Center(child: Text('Sin datos de temperatura para graficar'));
    }

    final spots = <FlSpot>[
      for (var i = 0; i < datos.length; i++)
        FlSpot(i.toDouble(), double.parse(datos[i].temperaturaC!.toStringAsFixed(1))),
    ];
    final color = Theme.of(context).colorScheme.primary;

    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: true, drawVerticalLine: false),
        borderData: FlBorderData(show: false),
        titlesData: const FlTitlesData(
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: true, reservedSize: 36),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: color,
            barWidth: 3,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(show: true, color: color.withValues(alpha: 0.15)),
          ),
        ],
      ),
    );
  }
}
