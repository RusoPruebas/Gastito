import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';

class AnadirGastoScreen extends StatelessWidget {
  const AnadirGastoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          tooltip: 'Cerrar',
          onPressed: () => context.pop(),
        ),
        title: const Text('Nuevo gasto'),
      ),
      body: const Padding(
        padding: EdgeInsets.all(20),
        child: Text(
          'Aquí irá el formulario: importe, comercio, fecha, categoría '
          'y método de pago.',
          style: TextStyle(color: AppColores.textoSuave),
        ),
      ),
    );
  }
}
