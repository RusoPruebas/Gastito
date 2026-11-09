enum MetodoPago { tarjeta, efectivo, bizum }

/// Un gasto apuntado.
class Gasto {
  const Gasto({
    required this.id,
    required this.centimos,
    required this.comercio,
    required this.categoriaId,
    required this.fecha,
    this.nota = '',
    this.metodoPago = MetodoPago.tarjeta,
    this.automatico = false,
  });

  final String id;

  /// El importe en CÉNTIMOS (34,20 € = 3420).
  /// Con decimales (double) los ordenadores cometen pequeños errores al sumar
  /// (0.1 + 0.2 = 0.30000000000000004), y con dinero eso no puede pasar.
  final int centimos;

  final String comercio;
  final String categoriaId;
  final DateTime fecha;
  final String nota;
  final MetodoPago metodoPago;

  /// true si lo ha apuntado el registro automático (Atajos / MacroDroid).
  final bool automatico;

  double get importe => centimos / 100;

  Gasto copyWith({
    int? centimos,
    String? comercio,
    String? categoriaId,
    DateTime? fecha,
    String? nota,
    MetodoPago? metodoPago,
  }) {
    return Gasto(
      id: id,
      centimos: centimos ?? this.centimos,
      comercio: comercio ?? this.comercio,
      categoriaId: categoriaId ?? this.categoriaId,
      fecha: fecha ?? this.fecha,
      nota: nota ?? this.nota,
      metodoPago: metodoPago ?? this.metodoPago,
      automatico: automatico,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'centimos': centimos,
        'comercio': comercio,
        'categoriaId': categoriaId,
        'fecha': fecha.toIso8601String(),
        'nota': nota,
        'metodoPago': metodoPago.name,
        'automatico': automatico,
      };

  factory Gasto.fromMap(Map<String, dynamic> m) => Gasto(
        id: m['id'] as String,
        centimos: m['centimos'] as int,
        comercio: m['comercio'] as String,
        categoriaId: m['categoriaId'] as String,
        fecha: DateTime.parse(m['fecha'] as String),
        nota: m['nota'] as String? ?? '',
        metodoPago: MetodoPago.values.byName(m['metodoPago'] as String? ?? 'tarjeta'),
        automatico: m['automatico'] as bool? ?? false,
      );
}
