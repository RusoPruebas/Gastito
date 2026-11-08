import 'package:flutter/material.dart';

import '../app/theme.dart';

/// Pantalla de relleno mientras construimos cada sección.
/// Se irá dejando de usar a medida que hagamos las pantallas de verdad.
class PantallaProvisional extends StatelessWidget {
  const PantallaProvisional({
    super.key,
    required this.titulo,
    required this.descripcion,
  });

  final String titulo;
  final String descripcion;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(titulo, style: AppTema.titulo()),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                descripcion,
                style: const TextStyle(color: AppColores.textoSuave),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
