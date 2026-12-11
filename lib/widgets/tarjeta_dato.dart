import 'package:flutter/material.dart';

/// Tarjeta para mostrar un valor (temperatura, humedad, presión).
class TarjetaDato extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String valor;

  const TarjetaDato({
    super.key,
    required this.icono,
    required this.titulo,
    required this.valor,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: Card(
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          child: Column(
            children: [
              Icon(icono, color: scheme.primary, size: 30),
              const SizedBox(height: 8),
              Text(titulo, style: Theme.of(context).textTheme.labelMedium),
              const SizedBox(height: 4),
              Text(valor,
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}
