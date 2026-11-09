import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/formato.dart';
import '../../app/theme.dart';
import '../../data/calculos.dart';
import '../../models/categoria.dart';

/// Tarjeta de Inicio con el gráfico de dónut y las 4 categorías con más gasto.
class TarjetaCategorias extends StatelessWidget {
  const TarjetaCategorias({
    super.key,
    required this.totales,
    required this.porId,
  });

  final List<TotalCategoria> totales;
  final Map<String, Categoria> porId;

  Color _color(String id) => porId[id]?.colorUi ?? AppColores.textoSuave;
  String _nombre(String id) => porId[id]?.nombre ?? 'Sin categoría';

  @override
  Widget build(BuildContext context) {
    final cuantas = totales.length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Semantics(
              label: 'Gráfico de gastos por categoría',
              child: SizedBox(
                width: 120,
                height: 120,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    PieChart(
                      PieChartData(
                        startDegreeOffset: -90, // empieza arriba, como un reloj
                        sectionsSpace: 2,
                        centerSpaceRadius: 38,
                        sections: [
                          for (final t in totales)
                            PieChartSectionData(
                              value: t.centimos.toDouble(),
                              color: _color(t.categoriaId),
                              radius: 20,
                              showTitle: false,
                            ),
                        ],
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('$cuantas', style: AppTema.titulo(tamano: 20)),
                        Text(
                          cuantas == 1 ? 'categoría' : 'categorías',
                          style: const TextStyle(fontSize: 11, color: AppColores.textoSuave),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final t in totales.take(4))
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: _color(t.categoriaId),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _nombre(t.categoriaId),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                          Text(
                            formatearEuros(t.centimos),
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  TextButton(
                    style: TextButton.styleFrom(padding: EdgeInsets.zero),
                    onPressed: () => context.go('/estadisticas'),
                    child: const Text('Ver todas'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}