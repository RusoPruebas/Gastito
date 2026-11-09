import 'package:flutter/painting.dart';

/// Una categoría de gasto: Comida, Casa, Transporte…
class Categoria {
  const Categoria({
    required this.id,
    required this.nombre,
    required this.icono,
    required this.color,
    this.predeterminada = false,
  });

  final String id;
  final String nombre;

  /// Nombre del icono (por ejemplo 'comida'). La pantalla lo traduce
  /// a un icono de verdad; así el dato no depende de Flutter.
  final String icono;

  /// Color guardado como número (0xFF1D7A4F), que es fácil de guardar.
  final int color;

  /// true si viene con la app; false si la ha creado el usuario.
  final bool predeterminada;

  Color get colorUi => Color(color);

  Categoria copyWith({String? nombre, String? icono, int? color}) {
    return Categoria(
      id: id,
      nombre: nombre ?? this.nombre,
      icono: icono ?? this.icono,
      color: color ?? this.color,
      predeterminada: predeterminada,
    );
  }

  /// Para guardar: convierte la categoría en un mapa de datos simples.
  Map<String, dynamic> toMap() => {
        'id': id,
        'nombre': nombre,
        'icono': icono,
        'color': color,
        'predeterminada': predeterminada,
      };

  /// Para leer: crea la categoría a partir del mapa guardado.
  factory Categoria.fromMap(Map<String, dynamic> m) => Categoria(
        id: m['id'] as String,
        nombre: m['nombre'] as String,
        icono: m['icono'] as String,
        color: m['color'] as int,
        predeterminada: m['predeterminada'] as bool? ?? false,
      );

  /// Las que vienen de serie, con los colores del diseño.
  static const predeterminadas = [
    Categoria(id: 'comida', nombre: 'Comida', icono: 'comida', color: 0xFF1D7A4F, predeterminada: true),
    Categoria(id: 'casa', nombre: 'Casa', icono: 'casa', color: 0xFF2257C9, predeterminada: true),
    Categoria(id: 'transporte', nombre: 'Transporte', icono: 'transporte', color: 0xFFC77700, predeterminada: true),
    Categoria(id: 'ocio', nombre: 'Ocio', icono: 'ocio', color: 0xFF6D3FC9, predeterminada: true),
    Categoria(id: 'compras', nombre: 'Compras', icono: 'compras', color: 0xFFB8256B, predeterminada: true),
    Categoria(id: 'salud', nombre: 'Salud', icono: 'salud', color: 0xFF0B7285, predeterminada: true),
    Categoria(id: 'suscripciones', nombre: 'Suscripciones', icono: 'suscripciones', color: 0xFF5E646C, predeterminada: true),
  ];
}
