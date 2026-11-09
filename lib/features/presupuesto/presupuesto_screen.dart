import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/formato.dart';
import '../../app/theme.dart';
import '../../data/calculos.dart';
import '../../data/providers.dart';
import '../../models/categoria.dart';
import '../../models/gasto.dart';
import '../../models/presupuesto.dart';
import '../../widgets/barra_progreso.dart';
import '../../widgets/dialogo_importe.dart';
import '../../widgets/icono_categoria.dart';

class PresupuestoScreen extends ConsumerWidget {
  const PresupuestoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final presupuesto = ref.watch(presupuestoProvider);
    final gastos = ref.watch(gastosProvider).value ?? const <Gasto>[];
    final categorias = ref.watch(categoriasProvider).value ?? const <Categoria>[];

    return SafeArea(
      child: presupuesto.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
        data: (p) {
          final delMes = gastosDelMes(gastos, DateTime.now());
          final gastadoPorCategoria = {
            for (final t in totalesPorCategoria(delMes)) t.categoriaId: t.centimos,
          };

          Future<void> guardar(Presupuesto nuevo) =>
              ref.read(presupuestoProvider.notifier).guardar(nuevo);

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            children: [
              Row(
                children: [
                  Expanded(child: Text('Presupuesto', style: AppTema.titulo())),
                  TextButton.icon(
                    onPressed: () => context.push('/categorias'),
                    icon: const Icon(Icons.category_outlined),
                    label: const Text('Categorías'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _TarjetaLimite(presupuesto: p, gastado: sumar(delMes), alGuardar: guardar),
              const SizedBox(height: 16),
              _TarjetaPorCategoria(
                presupuesto: p,
                categorias: categorias,
                gastadoPorCategoria: gastadoPorCategoria,
                alGuardar: guardar,
              ),
              const SizedBox(height: 16),
              _TarjetaAvisos(presupuesto: p, alGuardar: guardar),
            ],
          );
        },
      ),
    );
  }
}

// ─── Límite mensual ───────────────────────────────────────────────────

class _TarjetaLimite extends StatelessWidget {
  const _TarjetaLimite({
    required this.presupuesto,
    required this.gastado,
    required this.alGuardar,
  });

  final Presupuesto presupuesto;
  final int gastado;
  final Future<void> Function(Presupuesto) alGuardar;

  Future<void> _editar(BuildContext context) async {
    final nuevo = await pedirImporte(
      context,
      titulo: 'Límite mensual',
      inicial: presupuesto.limiteMensualCentimos,
      mostrarQuitar: presupuesto.tieneLimite,
    );
    if (nuevo != null) {
      await alGuardar(presupuesto.copyWith(limiteMensualCentimos: nuevo));
    }
  }

  String _estado() {
    final fraccion = gastado / presupuesto.limiteMensualCentimos;
    final porcentaje = (fraccion * 100).round();
    if (fraccion >= 1) return 'Usado un $porcentaje % · te has pasado';
    if (fraccion >= 0.8) return 'Usado un $porcentaje % · ojo, queda poco';
    return 'Usado un $porcentaje % · vas bien';
  }

  @override
  Widget build(BuildContext context) {
    const blancoSuave = Color(0xFFC9CCD1);
    final tiene = presupuesto.tieneLimite;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColores.texto,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Límite mensual', style: TextStyle(fontSize: 13, color: blancoSuave)),
                const SizedBox(height: 4),
                Text(
                  tiene ? formatearEuros(presupuesto.limiteMensualCentimos) : 'Sin límite',
                  style: AppTema.titulo(tamano: 32, color: Colors.white),
                ),
                const SizedBox(height: 4),
                Text(
                  tiene ? _estado() : 'Ponte uno para saber cuánto te queda',
                  style: const TextStyle(fontSize: 13, color: blancoSuave),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          OutlinedButton(
            onPressed: () => _editar(context),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: Color(0xFF4A4E55)),
              minimumSize: const Size(0, 44),
            ),
            child: Text(tiene ? 'Editar' : 'Poner'),
          ),
        ],
      ),
    );
  }
}

// ─── Límites por categoría ────────────────────────────────────────────

class _TarjetaPorCategoria extends StatelessWidget {
  const _TarjetaPorCategoria({
    required this.presupuesto,
    required this.categorias,
    required this.gastadoPorCategoria,
    required this.alGuardar,
  });

  final Presupuesto presupuesto;
  final List<Categoria> categorias;
  final Map<String, int> gastadoPorCategoria;
  final Future<void> Function(Presupuesto) alGuardar;

  Future<void> _editar(BuildContext context, Categoria c) async {
    final actual = presupuesto.limitesPorCategoria[c.id] ?? 0;
    final nuevo = await pedirImporte(
      context,
      titulo: 'Límite de ${c.nombre}',
      inicial: actual,
      mostrarQuitar: actual > 0,
    );
    if (nuevo == null) return;

    final limites = Map<String, int>.of(presupuesto.limitesPorCategoria);
    if (nuevo == 0) {
      limites.remove(c.id);
    } else {
      limites[c.id] = nuevo;
    }
    await alGuardar(presupuesto.copyWith(limitesPorCategoria: limites));
  }

  Future<void> _anadir(BuildContext context) async {
    final sinLimite = categorias
        .where((c) => !presupuesto.limitesPorCategoria.containsKey(c.id))
        .toList();
    if (sinLimite.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Todas las categorías tienen ya un límite')),
      );
      return;
    }

    final elegida = await showModalBottomSheet<Categoria>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final c in sinLimite)
              ListTile(
                leading: IconoCategoria(categoria: c, tamano: 36),
                title: Text(c.nombre),
                onTap: () => Navigator.pop(context, c),
              ),
          ],
        ),
      ),
    );
    if (elegida == null || !context.mounted) return;
    await _editar(context, elegida);
  }

  @override
  Widget build(BuildContext context) {
    final porId = {for (final c in categorias) c.id: c};
    // Las más "apuradas" primero.
    final conLimite = presupuesto.limitesPorCategoria.entries
        .where((e) => porId.containsKey(e.key))
        .toList()
      ..sort((a, b) {
        final fa = (gastadoPorCategoria[a.key] ?? 0) / a.value;
        final fb = (gastadoPorCategoria[b.key] ?? 0) / b.value;
        return fb.compareTo(fa);
      });

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Límites por categoría', style: AppTema.titulo(tamano: 17)),
            const SizedBox(height: 8),
            if (conLimite.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'Ponle un tope a las categorías en las que más se te va el dinero.',
                  style: TextStyle(fontSize: 13, color: AppColores.textoSuave),
                ),
              ),
            for (final e in conLimite)
              _FilaLimite(
                categoria: porId[e.key]!,
                gastado: gastadoPorCategoria[e.key] ?? 0,
                limite: e.value,
                alPulsar: () => _editar(context, porId[e.key]!),
              ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => _anadir(context),
              icon: const Icon(Icons.add),
              label: const Text('Añadir límite a una categoría'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColores.texto,
                side: const BorderSide(color: AppColores.borde),
                minimumSize: const Size.fromHeight(44),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilaLimite extends StatelessWidget {
  const _FilaLimite({
    required this.categoria,
    required this.gastado,
    required this.limite,
    required this.alPulsar,
  });

  final Categoria categoria;
  final int gastado;
  final int limite;
  final VoidCallback alPulsar;

  @override
  Widget build(BuildContext context) {
    final fraccion = gastado / limite;
    final estado = fraccion >= 1 ? 'Te has pasado' : '${(fraccion * 100).round()} %';

    return InkWell(
      onTap: alPulsar,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    categoria.nombre,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ),
                Flexible(
                  child: Text(
                    '${formatearEuros(gastado)} / ${formatearEuros(limite)} · $estado',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: fraccion >= 0.8 ? FontWeight.w700 : FontWeight.w500,
                      color: fraccion >= 0.8 ? colorTextoSegunUso(fraccion) : AppColores.textoSuave,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            BarraProgreso(fraccion: fraccion, alto: 8),
          ],
        ),
      ),
    );
  }
}

// ─── Avisos ───────────────────────────────────────────────────────────

class _TarjetaAvisos extends StatelessWidget {
  const _TarjetaAvisos({required this.presupuesto, required this.alGuardar});

  final Presupuesto presupuesto;
  final Future<void> Function(Presupuesto) alGuardar;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
              child: Text('Avisos', style: AppTema.titulo(tamano: 17)),
            ),
            SwitchListTile(
              title: const Text('Al llegar al 80 %'),
              subtitle: const Text('Del total o de una categoría'),
              value: presupuesto.avisoAl80,
              onChanged: (v) => alGuardar(presupuesto.copyWith(avisoAl80: v)),
            ),
            SwitchListTile(
              title: const Text('Al pasarme del límite'),
              subtitle: const Text('Aviso inmediato'),
              value: presupuesto.avisoAlPasarse,
              onChanged: (v) => alGuardar(presupuesto.copyWith(avisoAlPasarse: v)),
            ),
            SwitchListTile(
              title: const Text('Resumen semanal'),
              subtitle: const Text('Cada domingo por la tarde'),
              value: presupuesto.resumenSemanal,
              onChanged: (v) => alGuardar(presupuesto.copyWith(resumenSemanal: v)),
            ),
          ],
        ),
      ),
    );
  }
}