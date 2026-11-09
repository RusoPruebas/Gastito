import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/formato.dart';
import '../../app/theme.dart';
import '../../data/providers.dart';
import '../../models/categoria.dart';
import '../../widgets/icono_categoria.dart';

/// Versión de prueba: total del mes y lista de gastos para comprobar
/// el formulario. En el siguiente paso la convertimos en la del diseño.
class InicioScreen extends ConsumerWidget {
  const InicioScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gastos = ref.watch(gastosProvider);
    final categorias = ref.watch(categoriasProvider).value ?? const <Categoria>[];

    return SafeArea(
      child: gastos.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
        data: (lista) {
          final ahora = DateTime.now();
          final delMes = lista.where(
              (g) => g.fecha.year == ahora.year && g.fecha.month == ahora.month);
          final total = delMes.fold<int>(0, (suma, g) => suma + g.centimos);

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text('Inicio', style: AppTema.titulo()),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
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
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text('Todos los gastos', style: AppTema.titulo(tamano: 18)),
              const SizedBox(height: 4),
              if (lista.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    'Aún no hay gastos. Pulsa el botón verde + para añadir uno.',
                    style: TextStyle(color: AppColores.textoSuave),
                  ),
                ),
              for (final g in lista)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: _iconoPara(g.categoriaId, categorias),
                  title: Text(g.comercio, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(
                    _nombreCategoria(g.categoriaId, categorias),
                    style: const TextStyle(color: AppColores.textoSuave),
                  ),
                  trailing: Text(
                    '−${formatearEuros(g.centimos)}',
                    style: AppTema.titulo(tamano: 16, peso: FontWeight.w600),
                  ),
                  // Pulsar un gasto lo abre para editarlo.
                  onTap: () => context.push('/anadir', extra: g),
                ),
            ],
          );
        },
      ),
    );
  }

  Categoria? _buscar(String id, List<Categoria> categorias) {
    for (final c in categorias) {
      if (c.id == id) return c;
    }
    return null;
  }

  Widget _iconoPara(String id, List<Categoria> categorias) {
    final c = _buscar(id, categorias);
    if (c == null) return const Icon(Icons.label_outline);
    return IconoCategoria(categoria: c);
  }

  String _nombreCategoria(String id, List<Categoria> categorias) =>
      _buscar(id, categorias)?.nombre ?? 'Sin categoría';
}
