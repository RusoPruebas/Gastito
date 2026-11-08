import 'package:flutter/material.dart';

import '../../widgets/pantalla_provisional.dart';

class EstadisticasScreen extends StatelessWidget {
  const EstadisticasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PantallaProvisional(
      titulo: 'Estadísticas',
      descripcion: 'Aquí irán las barras de los últimos meses '
          'y el reparto por categoría.',
    );
  }
}
