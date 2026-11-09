import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/anadir_gasto/anadir_gasto_screen.dart';
import '../features/estadisticas/estadisticas_screen.dart';
import '../features/inicio/inicio_screen.dart';
import '../features/movimientos/movimientos_screen.dart';
import '../features/presupuesto/presupuesto_screen.dart';
import '../models/gasto.dart';
import '../widgets/shell_principal.dart';

/// Todas las rutas (pantallas) de la app.
final router = GoRouter(
  initialLocation: '/inicio',
  routes: [
    // Las 4 pestañas de la barra inferior.
    // "indexedStack" mantiene cada pestaña viva al cambiar de una a otra,
    // así no se pierde, por ejemplo, el scroll de Movimientos.
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          ShellPrincipal(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/inicio',
            builder: (context, state) => const InicioScreen(),
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/movimientos',
            builder: (context, state) => const MovimientosScreen(),
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/estadisticas',
            builder: (context, state) => const EstadisticasScreen(),
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/presupuesto',
            builder: (context, state) => const PresupuestoScreen(),
          ),
        ]),
      ],
    ),

    // Añadir gasto se abre por encima, a pantalla completa y sin barra inferior.
    // Si se le pasa un gasto en "extra", se abre en modo edición:
    //   context.push('/anadir', extra: gasto);
    GoRoute(
      path: '/anadir',
      pageBuilder: (context, state) => MaterialPage(
        fullscreenDialog: true,
        child: AnadirGastoScreen(gasto: state.extra as Gasto?),
      ),
    ),
  ],
);
