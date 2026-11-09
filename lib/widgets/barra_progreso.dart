import 'package:flutter/material.dart';

import '../app/theme.dart';

/// Verde si vas bien, naranja desde el 80 % y rojo si te has pasado.
Color colorSegunUso(double fraccion) {
  if (fraccion >= 1) return AppColores.rojo;
  if (fraccion >= 0.8) return AppColores.naranja;
  return AppColores.verde;
}

/// Lo mismo pero para textos (tonos más oscuros, que se leen mejor).
Color colorTextoSegunUso(double fraccion) {
  if (fraccion >= 1) return AppColores.rojo;
  if (fraccion >= 0.8) return AppColores.naranjaTexto;
  return AppColores.verdeOscuro;
}

/// Barra de progreso redondeada que cambia de color según lo gastado.
class BarraProgreso extends StatelessWidget {
  const BarraProgreso({super.key, required this.fraccion, this.alto = 10});

  /// 0.62 = 62 % usado. Puede pasar de 1 si te has pasado.
  final double fraccion;
  final double alto;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(alto / 2),
      child: LinearProgressIndicator(
        value: fraccion.clamp(0.0, 1.0),
        minHeight: alto,
        backgroundColor: AppColores.pista,
        color: colorSegunUso(fraccion),
        semanticsLabel: 'Presupuesto usado',
        semanticsValue: '${(fraccion * 100).round()} %',
      ),
    );
  }
}