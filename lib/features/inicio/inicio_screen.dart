import 'package:flutter/material.dart';

import '../../widgets/pantalla_provisional.dart';

class InicioScreen extends StatelessWidget {
  const InicioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PantallaProvisional(
      titulo: 'Inicio',
      descripcion: 'Aquí irá el resumen del mes: lo gastado, el presupuesto, '
          'el gráfico por categorías y los últimos movimientos.',
    );
  }
}
