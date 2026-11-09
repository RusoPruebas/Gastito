import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/formato.dart';
import '../../app/theme.dart';
import '../../data/calculos.dart';
import '../../models/presupuesto.dart';
import '../../widgets/barra_progreso.dart';

/// Tarjeta principal de Inicio: lo gastado frente al presupuesto.
class TarjetaPresupuesto extends StatelessWidget {
  const TarjetaPresupuesto({
    super.key,
    required this.gastado,
    required this.presupuesto,
  });

  final int gastado;
  final Presupuesto presupuesto;

  @override
  Widget build(BuildContext context) {
    final limite = presupuesto.limiteMensualCentimos;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Gastado este mes',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColores.textoSuave,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      formatearEuros(gastado),
                      style: AppTema.titulo(tamano: 40),
                    ),
                  ),
                ),
                if (limite > 0) ...[
                  const SizedBox(width: 8),
                  Text(
                    'de ${formatearEuros(limite)}',
                    style: const TextStyle(fontSize: 14, color: AppColores.textoSuave),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            if (limite > 0) ..._conLimite(limite) else ..._sinLimite(context),
          ],
        ),
      ),
    );
  }

  List<Widget> _conLimite(int limite) {
    final fraccion = gastado / limite;
    final restante = limite - gastado;
    final dias = diasRestantesDelMes(DateTime.now());

    return [
      BarraProgreso(fraccion: fraccion),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: Text(
              restante >= 0
                  ? 'Te quedan ${formatearEuros(restante)}'
                  : 'Te has pasado ${formatearEuros(-restante)}',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: colorTextoSegunUso(fraccion),
              ),
            ),
          ),
          Text(
            switch (dias) {
              0 => 'Último día del mes',
              1 => 'Queda 1 día',
              _ => '$dias días para fin de mes',
            },
            style: const TextStyle(fontSize: 13, color: AppColores.textoSuave),
          ),
        ],
      ),
    ];
  }

  List<Widget> _sinLimite(BuildContext context) {
    return [
      const Text(
        'Aún no tienes un presupuesto mensual.',
        style: TextStyle(fontSize: 13, color: AppColores.textoSuave),
      ),
      const SizedBox(height: 4),
      TextButton(
        style: TextButton.styleFrom(padding: EdgeInsets.zero),
        onPressed: () => context.go('/presupuesto'),
        child: const Text('Ponte un límite'),
      ),
    ];
  }
}