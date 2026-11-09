import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/providers.dart';
import '../../models/categoria.dart';
import '../../models/gasto.dart';
import '../../widgets/icono_categoria.dart';
import 'editor_categoria.dart';

class CategoriasScreen extends ConsumerWidget {
  const CategoriasScreen({super.key});

  Future<void> _borrar(
    BuildContext context,
    WidgetRef ref,
    Categoria c,
    int usos,
  ) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('¿Borrar «${c.nombre}»?'),
        content: Text(
          usos > 0
              ? 'Tiene $usos ${usos == 1 ? 'gasto' : 'gastos'}. Seguirán guardados, '
                  'pero aparecerán como «Sin categoría» hasta que los edites.'
              : 'No se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColores.rojo),
            child: const Text('Borrar'),
          ),
        ],
      ),
    );
    if (confirmado != true) return;

    await ref.read(categoriasProvider.notifier).borrar(c.id);

    // Si tenía un límite en el presupuesto, también lo quitamos.
    final presupuesto = ref.read(presupuestoProvider).value;
    if (presupuesto != null && presupuesto.limitesPorCategoria.containsKey(c.id)) {
      final limites = Map<String, int>.of(presupuesto.limitesPorCategoria)..remove(c.id);
      await ref
          .read(presupuestoProvider.notifier)
          .guardar(presupuesto.copyWith(limitesPorCategoria: limites));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categorias = ref.watch(categoriasProvider);
    final gastos = ref.watch(gastosProvider).value ?? const <Gasto>[];

    // Cuántos gastos tiene cada categoría.
    final usos = <String, int>{};
    for (final g in gastos) {
      usos[g.categoriaId] = (usos[g.categoriaId] ?? 0) + 1;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Categorías')),
      body: categorias.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
        data: (lista) {
          final deSerie = lista.where((c) => c.predeterminada).toList();
          final mias = lista.where((c) => !c.predeterminada).toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              const _TituloSeccion('PREDETERMINADAS'),
              Card(
                child: Column(
                  children: [
                    for (final c in deSerie) _Fila(categoria: c, usos: usos[c.id] ?? 0),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const _TituloSeccion('MIS CATEGORÍAS'),
              Card(
                child: mias.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.all(20),
                        child: Text(
                          'Aún no has creado ninguna. Crea las tuyas para cosas como '
                          'mascotas, gimnasio o viajes.',
                          style: TextStyle(color: AppColores.textoSuave),
                        ),
                      )
                    : Column(
                        children: [
                          for (final c in mias)
                            _Fila(
                              categoria: c,
                              usos: usos[c.id] ?? 0,
                              alEditar: () => abrirEditorCategoria(context, categoria: c),
                              alBorrar: () => _borrar(context, ref, c, usos[c.id] ?? 0),
                            ),
                        ],
                      ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: FilledButton.icon(
            onPressed: () => abrirEditorCategoria(context),
            icon: const Icon(Icons.add),
            label: const Text('Nueva categoría'),
          ),
        ),
      ),
    );
  }
}

class _TituloSeccion extends StatelessWidget {
  const _TituloSeccion(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        texto,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColores.textoSuave,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

enum _Accion { editar, borrar }

class _Fila extends StatelessWidget {
  const _Fila({
    required this.categoria,
    required this.usos,
    this.alEditar,
    this.alBorrar,
  });

  final Categoria categoria;
  final int usos;
  final VoidCallback? alEditar;
  final VoidCallback? alBorrar;

  @override
  Widget build(BuildContext context) {
    final editable = alEditar != null;

    return ListTile(
      leading: IconoCategoria(categoria: categoria, tamano: 38),
      title: Text(categoria.nombre, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(
        usos == 0 ? 'Sin gastos' : '$usos ${usos == 1 ? 'gasto' : 'gastos'}',
        style: const TextStyle(color: AppColores.textoSuave),
      ),
      onTap: alEditar,
      trailing: editable
          ? PopupMenuButton<_Accion>(
              tooltip: 'Opciones',
              onSelected: (accion) =>
                  accion == _Accion.editar ? alEditar!() : alBorrar!(),
              itemBuilder: (_) => const [
                PopupMenuItem(value: _Accion.editar, child: Text('Editar')),
                PopupMenuItem(value: _Accion.borrar, child: Text('Borrar')),
              ],
            )
          : null,
    );
  }
}