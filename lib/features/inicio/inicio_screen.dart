import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/formato.dart';
import '../../app/theme.dart';
import '../../data/generar_id.dart';
import '../../data/providers.dart';
import '../../models/gasto.dart';

/// De momento, una versión de prueba para comprobar que los datos
/// se guardan. En el siguiente paso la convertimos en la pantalla del diseño.
class InicioScreen extends ConsumerWidget {
  const InicioScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gastos = ref.watch(gastosProvider);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Inicio', style: AppTema.titulo()),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: gastos.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => Text('Error: $error'),
                data: (lista) {
                  final ahora = DateTime.now();
                  final delMes = lista.where((g) =>
                      g.fecha.year == ahora.year && g.fecha.month == ahora.month);
                  final total = delMes.fold<int>(0, (suma, g) => suma + g.centimos);

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Gastado este mes',
                        style: TextStyle(fontSize: 13, color: AppColores.textoSuave),
                      ),
                      const SizedBox(height: 8),
                      Text(formatearEuros(total), style: AppTema.titulo(tamano: 40)),
                      const SizedBox(height: 4),
                      Text(
                        '${delMes.length} gastos apuntados',
                        style: const TextStyle(color: AppColores.textoSuave),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Prueba temporal: añade gastos y recarga la página. '
            'Si el total se mantiene, se están guardando bien.',
            style: TextStyle(color: AppColores.textoSuave),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () {
              ref.read(gastosProvider.notifier).guardar(
                    Gasto(
                      id: generarId(),
                      centimos: 500 + Random().nextInt(4500), // entre 5 y 50 €
                      comercio: 'Gasto de prueba',
                      categoriaId: 'comida',
                      fecha: DateTime.now(),
                    ),
                  );
            },
            child: const Text('Añadir gasto de prueba'),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () async {
              final lista = ref.read(gastosProvider).value ?? [];
              final notifier = ref.read(gastosProvider.notifier);
              for (final g in lista.where((g) => g.comercio == 'Gasto de prueba')) {
                await notifier.borrar(g.id);
              }
            },
            child: const Text('Borrar los gastos de prueba'),
          ),
        ],
      ),
    );
  }
}
