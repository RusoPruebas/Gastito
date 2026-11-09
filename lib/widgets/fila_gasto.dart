import 'package:flutter/material.dart';

import '../app/formato.dart';
import '../app/theme.dart';
import '../models/categoria.dart';
import '../models/gasto.dart';
import 'icono_categoria.dart';

/// Una fila de la lista de gastos: icono, comercio, categoría e importe.
/// La usan Movimientos y, más adelante, Inicio.
class FilaGasto extends StatelessWidget {
  const FilaGasto({
    super.key,
    required this.gasto,
    required this.categoria,
    this.alPulsar,
  });

  final Gasto gasto;
  final Categoria? categoria; // puede ser null si se borró la categoría
  final VoidCallback? alPulsar;

  @override
  Widget build(BuildContext context) {
    final c = categoria;

    return InkWell(
      onTap: alPulsar,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            if (c != null)
              IconoCategoria(categoria: c)
            else
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColores.pista,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.label_outline, color: AppColores.textoSuave),
              ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    gasto.comercio,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          '${c?.nombre ?? 'Sin categoría'} · ',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13, color: AppColores.textoSuave),
                        ),
                      ),
                      if (gasto.automatico)
                        const _EtiquetaAuto()
                      else
                        const Text(
                          'Manual',
                          style: TextStyle(fontSize: 13, color: AppColores.textoSuave),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '−${formatearEuros(gasto.centimos)}',
              style: AppTema.titulo(tamano: 16, peso: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

/// El rayito verde de "apuntado solo".
class _EtiquetaAuto extends StatelessWidget {
  const _EtiquetaAuto();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.bolt, size: 14, color: AppColores.verdeOscuro),
        Text(
          'Auto',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColores.verdeOscuro,
          ),
        ),
      ],
    );
  }
}