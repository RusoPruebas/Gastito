import 'package:flutter/material.dart';

import '../models/categoria.dart';

/// Traduce el nombre del icono guardado en la categoría a un icono de verdad.
IconData iconoDeCategoria(String clave) {
  return switch (clave) {
    'comida' => Icons.shopping_cart_outlined,
    'casa' => Icons.home_outlined,
    'transporte' => Icons.directions_car_outlined,
    'ocio' => Icons.local_activity_outlined,
    'compras' => Icons.shopping_bag_outlined,
    'salud' => Icons.favorite_border,
    'suscripciones' => Icons.autorenew,
    'mascotas' => Icons.pets_outlined,
    'gimnasio' => Icons.fitness_center,
    'viajes' => Icons.flight_outlined,
    'regalos' => Icons.card_giftcard,
    'educacion' => Icons.school_outlined,
    _ => Icons.label_outline,
  };
}

/// Iconos que se podrán elegir al crear una categoría nueva.
const iconosDisponibles = [
  'comida', 'casa', 'transporte', 'ocio', 'compras', 'salud',
  'suscripciones', 'mascotas', 'gimnasio', 'viajes', 'regalos', 'educacion',
];

/// El cuadradito de color con el icono de la categoría.
class IconoCategoria extends StatelessWidget {
  const IconoCategoria({super.key, required this.categoria, this.tamano = 42});

  final Categoria categoria;
  final double tamano;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: tamano,
      height: tamano,
      decoration: BoxDecoration(
        color: categoria.colorUi.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(tamano * 0.29),
      ),
      child: Icon(
        iconoDeCategoria(categoria.icono),
        color: categoria.colorUi,
        size: tamano * 0.48,
      ),
    );
  }
}
