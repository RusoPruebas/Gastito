import 'package:flutter/material.dart';

import '../app/theme.dart';

/// Barra inferior: Inicio, Movimientos, botón de añadir, Estadísticas y Presupuesto.
class BarraNavegacion extends StatelessWidget {
  const BarraNavegacion({
    super.key,
    required this.indiceActual,
    required this.alPulsar,
    required this.alAnadir,
  });

  final int indiceActual;
  final ValueChanged<int> alPulsar;
  final VoidCallback alAnadir;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColores.tarjeta,
        border: Border(top: BorderSide(color: AppColores.borde)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              _Elemento(
                icono: Icons.home_outlined,
                texto: 'Inicio',
                activo: indiceActual == 0,
                alPulsar: () => alPulsar(0),
              ),
              _Elemento(
                icono: Icons.format_list_bulleted,
                texto: 'Movimientos',
                activo: indiceActual == 1,
                alPulsar: () => alPulsar(1),
              ),
              Expanded(child: Center(child: _BotonAnadir(alPulsar: alAnadir))),
              _Elemento(
                icono: Icons.bar_chart_rounded,
                texto: 'Estadísticas',
                activo: indiceActual == 2,
                alPulsar: () => alPulsar(2),
              ),
              _Elemento(
                icono: Icons.track_changes,
                texto: 'Presupuesto',
                activo: indiceActual == 3,
                alPulsar: () => alPulsar(3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Elemento extends StatelessWidget {
  const _Elemento({
    required this.icono,
    required this.texto,
    required this.activo,
    required this.alPulsar,
  });

  final IconData icono;
  final String texto;
  final bool activo;
  final VoidCallback alPulsar;

  @override
  Widget build(BuildContext context) {
    final color = activo ? AppColores.verde : AppColores.textoSuave;

    return Expanded(
      child: InkWell(
        onTap: alPulsar,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icono, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              texto,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: activo ? FontWeight.w600 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// El botón verde redondo del centro, un poco elevado sobre la barra.
class _BotonAnadir extends StatelessWidget {
  const _BotonAnadir({required this.alPulsar});

  final VoidCallback alPulsar;

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: const Offset(0, -16),
      child: Tooltip(
        message: 'Añadir gasto',
        child: Material(
          color: AppColores.verde,
          shape: const CircleBorder(),
          elevation: 6,
          shadowColor: AppColores.verde.withValues(alpha: 0.5),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: alPulsar,
            child: const SizedBox(
              width: 58,
              height: 58,
              child: Icon(Icons.add, color: Colors.white, size: 28),
            ),
          ),
        ),
      ),
    );
  }
}
