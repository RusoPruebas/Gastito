import '../models/gasto.dart';

// Cálculos con los gastos que usan varias pantallas
// (Inicio, Estadísticas, Presupuesto). Así no se repiten en cada una.

bool esDelMes(DateTime fecha, DateTime mes) =>
    fecha.year == mes.year && fecha.month == mes.month;

List<Gasto> gastosDelMes(List<Gasto> gastos, DateTime mes) =>
    gastos.where((g) => esDelMes(g.fecha, mes)).toList();

/// Suma los importes (en céntimos).
int sumar(Iterable<Gasto> gastos) =>
    gastos.fold<int>(0, (suma, g) => suma + g.centimos);

/// Lo gastado en una categoría.
class TotalCategoria {
  const TotalCategoria(this.categoriaId, this.centimos);

  final String categoriaId;
  final int centimos;
}

/// Agrupa los gastos por categoría, de la que más a la que menos.
List<TotalCategoria> totalesPorCategoria(Iterable<Gasto> gastos) {
  final acumulado = <String, int>{};
  for (final g in gastos) {
    acumulado[g.categoriaId] = (acumulado[g.categoriaId] ?? 0) + g.centimos;
  }
  final lista = [
    for (final e in acumulado.entries) TotalCategoria(e.key, e.value),
  ];
  lista.sort((a, b) => b.centimos.compareTo(a.centimos));
  return lista;
}

/// Días que quedan para acabar el mes (0 = hoy es el último día).
int diasRestantesDelMes(DateTime hoy) {
  // El "día 0" del mes siguiente es el último día de este mes.
  final ultimoDia = DateTime(hoy.year, hoy.month + 1, 0).day;
  return ultimoDia - hoy.day;
}