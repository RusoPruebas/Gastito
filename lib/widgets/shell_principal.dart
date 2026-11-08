import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'barra_navegacion.dart';

/// El "marco" que rodea las 4 pestañas: el contenido arriba y la barra abajo.
class ShellPrincipal extends StatelessWidget {
  const ShellPrincipal({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: BarraNavegacion(
        indiceActual: navigationShell.currentIndex,
        alPulsar: (indice) => navigationShell.goBranch(
          indice,
          // Si pulsas la pestaña en la que ya estás, vuelve a su inicio.
          initialLocation: indice == navigationShell.currentIndex,
        ),
        alAnadir: () => context.push('/anadir'),
      ),
    );
  }
}
