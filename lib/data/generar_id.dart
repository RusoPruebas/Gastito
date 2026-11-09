import 'dart:math';

final _azar = Random();

/// Crea un identificador único para un gasto o una categoría nueva.
/// Mezcla la hora exacta con un número al azar.
String generarId() =>
    '${DateTime.now().microsecondsSinceEpoch}-${_azar.nextInt(1000000)}';
