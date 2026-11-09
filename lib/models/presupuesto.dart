/// El presupuesto del usuario y sus avisos.
class Presupuesto {
  const Presupuesto({
    this.limiteMensualCentimos = 0,
    this.limitesPorCategoria = const {},
    this.avisoAl80 = true,
    this.avisoAlPasarse = true,
    this.resumenSemanal = false,
  });

  /// Límite total del mes en céntimos. 0 = sin límite.
  final int limiteMensualCentimos;

  /// Límites por categoría: id de la categoría → céntimos.
  final Map<String, int> limitesPorCategoria;

  final bool avisoAl80;
  final bool avisoAlPasarse;
  final bool resumenSemanal;

  bool get tieneLimite => limiteMensualCentimos > 0;

  Presupuesto copyWith({
    int? limiteMensualCentimos,
    Map<String, int>? limitesPorCategoria,
    bool? avisoAl80,
    bool? avisoAlPasarse,
    bool? resumenSemanal,
  }) {
    return Presupuesto(
      limiteMensualCentimos: limiteMensualCentimos ?? this.limiteMensualCentimos,
      limitesPorCategoria: limitesPorCategoria ?? this.limitesPorCategoria,
      avisoAl80: avisoAl80 ?? this.avisoAl80,
      avisoAlPasarse: avisoAlPasarse ?? this.avisoAlPasarse,
      resumenSemanal: resumenSemanal ?? this.resumenSemanal,
    );
  }

  Map<String, dynamic> toMap() => {
        'limiteMensualCentimos': limiteMensualCentimos,
        'limitesPorCategoria': limitesPorCategoria,
        'avisoAl80': avisoAl80,
        'avisoAlPasarse': avisoAlPasarse,
        'resumenSemanal': resumenSemanal,
      };

  factory Presupuesto.fromMap(Map<String, dynamic> m) => Presupuesto(
        limiteMensualCentimos: m['limiteMensualCentimos'] as int? ?? 0,
        limitesPorCategoria: Map<String, int>.from(
          m['limitesPorCategoria'] as Map? ?? const {},
        ),
        avisoAl80: m['avisoAl80'] as bool? ?? true,
        avisoAlPasarse: m['avisoAlPasarse'] as bool? ?? true,
        resumenSemanal: m['resumenSemanal'] as bool? ?? false,
      );
}
