import 'package:flutter/material.dart';

import '../../widgets/pantalla_provisional.dart';

class MovimientosScreen extends StatelessWidget {
  const MovimientosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PantallaProvisional(
      titulo: 'Movimientos',
      descripcion: 'Aquí irá la lista de gastos agrupada por día, '
          'con buscador y filtros.',
    );
  }
}
