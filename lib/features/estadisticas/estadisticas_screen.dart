import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/formato.dart';
import '../../app/theme.dart';
import '../../data/calculos.dart';
import '../../data/providers.dart';
import '../../models/categoria.dart';
import '../../models/gasto.dart';

enum _Vista { semana, mes, anio }

const _meses = ['Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun', 'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'];
const _dias = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];
const _verdeSuave = Color(0xFFBFDCCB);

/// Un "tramo" es cada barra del gráfico: un día, un mes…
class _Tramo {
  const _Tramo({
    required this.etiqueta,
    required this.nombre,
    required this.inicio,
    required this.fin,
  });

  final String etiqueta; // lo que sale debajo de la barra ("Nov")
  final String nombre; // el nombre completo ("noviembre 2026")
  final DateTime inicio; // incluido
  final DateTime fin; // NO incluido

  bool contiene(DateTime fecha) => !fecha.isBefore(inicio) && fecha.isBefore(fin);
}

String _capitalizar(String t) => t.isEmpty ? t : t[0].toUpperCase() + t.substring(1);

List<_Tramo> _crearTramos(_Vista vista, DateTime hoy) {
  switch (vista) {
    case _Vista.semana:
      // Los últimos 7 días, acabando hoy.
      return [
        for (var i = 6; i >= 0; i--)
          () {
            final d = DateTime(hoy.year, hoy.month, hoy.day - i);
            return _Tramo(
              etiqueta: _dias[d.weekday - 1],
              nombre: _capitalizar(DateFormat("EEEE d 'de' MMMM", 'es').format(d)),
              inicio: d,
              fin: DateTime(d.year, d.month, d.day + 1),
            );
          }(),
      ];
    case _Vista.mes:
      // Los últimos 6 meses, acabando en el actual.
      return [
        for (var i = 5; i >= 0; i--)
          () {
            final m = DateTime(hoy.year, hoy.month - i);
            return _Tramo(
              etiqueta: _meses[m.month - 1],
              nombre: _capitalizar(DateFormat('MMMM y', 'es').format(m)),
              inicio: m,
              fin: DateTime(m.year, m.month + 1),
            );
          }(),
      ];
    case _Vista.anio:
      // Los 12 meses del año actual.
      return [
        for (var mes = 1; mes <= 12; mes++)
          _Tramo(
            etiqueta: _meses[mes - 1][0], // solo la inicial, para que quepan
            nombre: _capitalizar(DateFormat('MMMM y', 'es').format(DateTime(hoy.year, mes))),
            inicio: DateTime(hoy.year, mes),
            fin: DateTime(hoy.year, mes + 1),
          ),
      ];
  }
}

/// La barra que corresponde a "ahora" en cada vista.
int _indiceActual(_Vista vista, DateTime hoy) => switch (vista) {
      _Vista.semana => 6,
      _Vista.mes => 5,
      _Vista.anio => hoy.month - 1,
    };

class EstadisticasScreen extends ConsumerStatefulWidget {
  const EstadisticasScreen({super.key});

  @override
  ConsumerState<EstadisticasScreen> createState() => _EstadisticasScreenState();
}

class _EstadisticasScreenState extends ConsumerState<EstadisticasScreen> {
  _Vista _vista = _Vista.mes;
  int? _seleccionado; // barra elegida; null = la actual

  @override
  Widget build(BuildContext context) {
    final gastos = ref.watch(gastosProvider);
    final categorias = ref.watch(categoriasProvider).value ?? const <Categoria>[];
    final porId = {for (final c in categorias) c.id: c};

    return SafeArea(
      child: gastos.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
        data: (lista) {
          final hoy = DateTime.now();
          final tramos = _crearTramos(_vista, hoy);
          final actual = _indiceActual(_vista, hoy);
          final elegido = _seleccionado ?? actual;
          final totales = [
            for (final t in tramos) sumar(lista.where((g) => t.contiene(g.fecha))),
          ];
          final gastosElegidos =
              lista.where((g) => tramos[elegido].contiene(g.fecha)).toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            children: [
              Text('Estadísticas', style: AppTema.titulo()),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<_Vista>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(value: _Vista.semana, label: Text('Semana')),
                    ButtonSegment(value: _Vista.mes, label: Text('Mes')),
                    ButtonSegment(value: _Vista.anio, label: Text('Año')),
                  ],
                  selected: {_vista},
                  onSelectionChanged: (s) => setState(() {
                    _vista = s.first;
                    _seleccionado = null; // volvemos a la barra actual
                  }),
                ),
              ),
              const SizedBox(height: 16),
              _TarjetaGrafico(
                vista: _vista,
                tramos: tramos,
                totales: totales,
                actual: actual,
                elegido: elegido,
                alElegir: (i) => setState(() => _seleccionado = i),
              ),
              const SizedBox(height: 16),
              _TarjetaCategorias(
                titulo: tramos[elegido].nombre,
                gastos: gastosElegidos,
                porId: porId,
              ),
            ],
          );
        },
      ),
    );
  }
}

// ─── Gráfico de barras ────────────────────────────────────────────────

class _TarjetaGrafico extends StatelessWidget {
  const _TarjetaGrafico({
    required this.vista,
    required this.tramos,
    required this.totales,
    required this.actual,
    required this.elegido,
    required this.alElegir,
  });

  final _Vista vista;
  final List<_Tramo> tramos;
  final List<int> totales;
  final int actual;
  final int elegido;
  final ValueChanged<int> alElegir;

  /// Devuelve (texto, céntimos) de la media según la vista.
  (String, int) _media() {
    switch (vista) {
      case _Vista.semana:
        return ('Media por día', (totales.reduce((a, b) => a + b) / 7).round());
      case _Vista.mes:
        // Media de los meses anteriores que tienen gastos (sin contar el actual,
        // que aún no ha terminado).
        final anteriores = totales.sublist(0, actual).where((t) => t > 0).toList();
        if (anteriores.isEmpty) return ('Media mensual', totales[actual]);
        return (
          'Media de meses anteriores',
          (anteriores.reduce((a, b) => a + b) / anteriores.length).round(),
        );
      case _Vista.anio:
        final hastaHoy = totales.sublist(0, actual + 1);
        return (
          'Media mensual',
          (hastaHoy.reduce((a, b) => a + b) / hastaHoy.length).round(),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = totales.reduce((a, b) => a + b);
    final (textoMedia, media) = _media();
    final maximo = totales.reduce((a, b) => a > b ? a : b) / 100;
    final anchoBarra = switch (vista) {
      _Vista.semana => 22.0,
      _Vista.mes => 26.0,
      _Vista.anio => 14.0,
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: _Dato(texto: 'Total', centimos: total)),
                Expanded(child: _Dato(texto: textoMedia, centimos: media)),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 170,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: maximo == 0 ? 1 : maximo * 1.15,
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 26,
                        getTitlesWidget: (valor, meta) {
                          final i = valor.toInt();
                          if (i < 0 || i >= tramos.length) return const SizedBox.shrink();
                          final marcado = i == elegido;
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              tramos[i].etiqueta,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: marcado ? FontWeight.w700 : FontWeight.w500,
                                color: marcado ? AppColores.texto : AppColores.textoSuave,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  // Tocar una barra la elige y cambia el desglose de abajo.
                  barTouchData: BarTouchData(
                    enabled: true,
                    handleBuiltInTouches: false,
                    touchCallback: (evento, respuesta) {
                      final spot = respuesta?.spot;
                      if (evento is FlTapUpEvent && spot != null) {
                        alElegir(spot.touchedBarGroupIndex);
                      }
                    },
                  ),
                  barGroups: [
                    for (var i = 0; i < tramos.length; i++)
                      BarChartGroupData(
                        x: i,
                        barRods: [
                          BarChartRodData(
                            toY: totales[i] / 100,
                            width: anchoBarra,
                            color: i == elegido ? AppColores.verde : _verdeSuave,
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '${tramos[elegido].nombre}: ${formatearEuros(totales[elegido])}',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const Text(
              'Toca una barra para ver su detalle',
              style: TextStyle(fontSize: 12, color: AppColores.textoSuave),
            ),
          ],
        ),
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato({required this.texto, required this.centimos});

  final String texto;
  final int centimos;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(texto, style: const TextStyle(fontSize: 13, color: AppColores.textoSuave)),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(formatearEuros(centimos), style: AppTema.titulo(tamano: 24)),
        ),
      ],
    );
  }
}

// ─── Desglose por categoría ───────────────────────────────────────────

class _TarjetaCategorias extends StatelessWidget {
  const _TarjetaCategorias({
    required this.titulo,
    required this.gastos,
    required this.porId,
  });

  final String titulo;
  final List<Gasto> gastos;
  final Map<String, Categoria> porId;

  @override
  Widget build(BuildContext context) {
    final totales = totalesPorCategoria(gastos);
    final total = sumar(gastos);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Por categoría', style: AppTema.titulo(tamano: 17)),
            Text(titulo, style: const TextStyle(fontSize: 13, color: AppColores.textoSuave)),
            const SizedBox(height: 12),
            if (totales.isEmpty)
              const Text(
                'Sin gastos en este periodo.',
                style: TextStyle(color: AppColores.textoSuave),
              ),
            for (final t in totales)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: _FilaCategoria(
                  categoria: porId[t.categoriaId],
                  centimos: t.centimos,
                  fraccion: t.centimos / total,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _FilaCategoria extends StatelessWidget {
  const _FilaCategoria({
    required this.categoria,
    required this.centimos,
    required this.fraccion,
  });

  final Categoria? categoria;
  final int centimos;
  final double fraccion;

  @override
  Widget build(BuildContext context) {
    final color = categoria?.colorUi ?? AppColores.textoSuave;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                categoria?.nombre ?? 'Sin categoría',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
            Text(
              '${formatearEuros(centimos)} · ${(fraccion * 100).round()} %',
              style: const TextStyle(fontSize: 13),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: fraccion,
            minHeight: 8,
            backgroundColor: AppColores.pista,
            color: color,
          ),
        ),
      ],
    );
  }
}