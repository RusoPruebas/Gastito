import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/theme.dart';
import '../../data/calculos.dart';
import '../../data/providers.dart';
import '../../data/sesion.dart';
import '../../models/categoria.dart';
import '../../models/presupuesto.dart';
import '../../widgets/fila_gasto.dart';
import 'tarjeta_categorias.dart';
import 'tarjeta_presupuesto.dart';

class InicioScreen extends ConsumerWidget {
  const InicioScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gastos = ref.watch(gastosProvider);
    final presupuesto = ref.watch(presupuestoProvider).value ?? const Presupuesto();
    final categorias = ref.watch(categoriasProvider).value ?? const <Categoria>[];
    final porId = {for (final c in categorias) c.id: c};

    return SafeArea(
      child: gastos.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
        data: (lista) {
          final ahora = DateTime.now();
          final delMes = gastosDelMes(lista, ahora);
          final totales = totalesPorCategoria(delMes);
          final ultimos = lista.take(3).toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            children: [
              _Cabecera(mes: ahora),
              const SizedBox(height: 16),
              TarjetaPresupuesto(gastado: sumar(delMes), presupuesto: presupuesto),
              const SizedBox(height: 16),
              if (totales.isNotEmpty) ...[
                TarjetaCategorias(totales: totales, porId: porId),
                const SizedBox(height: 24),
              ],
              Row(
                children: [
                  Expanded(
                    child: Text('Últimos movimientos', style: AppTema.titulo(tamano: 18)),
                  ),
                  if (lista.isNotEmpty)
                    TextButton(
                      onPressed: () => context.go('/movimientos'),
                      child: const Text('Ver todo'),
                    ),
                ],
              ),
              if (lista.isEmpty)
                const _SinGastos()
              else
                for (final g in ultimos)
                  FilaGasto(
                    gasto: g,
                    categoria: porId[g.categoriaId],
                    alPulsar: () => context.push('/anadir', extra: g),
                  ),
            ],
          );
        },
      ),
    );
  }
}

enum _OpcionCuenta { categorias, salir }

class _Cabecera extends ConsumerWidget {
  const _Cabecera({required this.mes});

  final DateTime mes;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sesion = ref.watch(sesionProvider);
    final nombreMes = DateFormat('MMMM y', 'es').format(mes);
    final inicial = (sesion?.nombre.isNotEmpty ?? false) ? sesion!.nombre[0].toUpperCase() : '?';

    Future<void> alElegir(_OpcionCuenta opcion) async {
      switch (opcion) {
        case _OpcionCuenta.categorias:
          context.push('/categorias');
        case _OpcionCuenta.salir:
          await ref.read(sesionProvider.notifier).cerrar();
          if (context.mounted) context.go('/acceso');
      }
    }

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                sesion == null ? 'Hola' : 'Hola, ${sesion.nombre}',
                style: const TextStyle(fontSize: 13, color: AppColores.textoSuave),
              ),
              const SizedBox(height: 2),
              Text(
                nombreMes[0].toUpperCase() + nombreMes.substring(1),
                style: AppTema.titulo(tamano: 22),
              ),
            ],
          ),
        ),
        // Chip verde que lleva al registro automático.
        Material(
          color: AppColores.verdeClaro,
          shape: const StadiumBorder(),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: () => context.push('/automatico'),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.bolt, size: 16, color: AppColores.verdeOscuro),
                  SizedBox(width: 4),
                  Text(
                    'Auto',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColores.verdeOscuro,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 4),
        // Menú de la cuenta: la inicial del nombre en un círculo.
        PopupMenuButton<_OpcionCuenta>(
          tooltip: 'Mi cuenta',
          onSelected: alElegir,
          itemBuilder: (_) => [
            if (sesion != null)
              PopupMenuItem(
                enabled: false,
                child: Text(sesion.email, style: const TextStyle(fontSize: 13)),
              ),
            const PopupMenuItem(value: _OpcionCuenta.categorias, child: Text('Categorías')),
            const PopupMenuItem(value: _OpcionCuenta.salir, child: Text('Cerrar sesión')),
          ],
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: CircleAvatar(
              radius: 18,
              backgroundColor: AppColores.verde,
              child: Text(
                inicial,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SinGastos extends StatelessWidget {
  const _SinGastos();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(Icons.receipt_long_outlined, size: 40, color: AppColores.textoSuave),
            const SizedBox(height: 12),
            const Text(
              'Todavía no has apuntado ningún gasto.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColores.textoSuave),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.push('/anadir'),
              child: const Text('Apuntar mi primer gasto'),
            ),
          ],
        ),
      ),
    );
  }
}