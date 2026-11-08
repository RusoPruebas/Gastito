import 'package:flutter/material.dart';

import '../../widgets/pantalla_provisional.dart';

class PresupuestoScreen extends StatelessWidget {
  const PresupuestoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PantallaProvisional(
      titulo: 'Presupuesto',
      descripcion: 'Aquí irán el límite mensual, los límites por categoría '
          'y los avisos.',
    );
  }
}
