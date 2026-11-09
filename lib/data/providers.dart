import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/categoria.dart';
import '../models/gasto.dart';
import '../models/presupuesto.dart';
import 'local/repositorios_locales.dart';
import 'repositorios.dart';

// ─── Qué repositorio se usa ───────────────────────────────────────────
// ESTE es el único sitio que habrá que tocar para pasar a Supabase:
// cambiar GastosRepositoryLocal() por GastosRepositorySupabase(), etc.

final gastosRepositoryProvider =
    Provider<GastosRepository>((ref) => GastosRepositoryLocal());

final categoriasRepositoryProvider =
    Provider<CategoriasRepository>((ref) => CategoriasRepositoryLocal());

final presupuestoRepositoryProvider =
    Provider<PresupuestoRepository>((ref) => PresupuestoRepositoryLocal());

// ─── Los datos que usan las pantallas ─────────────────────────────────
// Una pantalla hace ref.watch(gastosProvider) y se redibuja sola
// cada vez que se guarda o se borra un gasto.

class GastosNotifier extends AsyncNotifier<List<Gasto>> {
  GastosRepository get _repo => ref.read(gastosRepositoryProvider);

  @override
  Future<List<Gasto>> build() => ref.watch(gastosRepositoryProvider).obtenerTodos();

  // Guardamos y luego ponemos nosotros mismos la lista nueva en "state".
  // (Antes usábamos ref.invalidateSelf() + await future, pero en Riverpod 3
  // eso falla: al reconstruirse el provider, el "ref" viejo deja de valer.)
  Future<void> guardar(Gasto gasto) async {
    final repo = _repo;
    await repo.guardar(gasto);
    state = AsyncData(await repo.obtenerTodos());
  }

  Future<void> borrar(String id) async {
    final repo = _repo;
    await repo.borrar(id);
    state = AsyncData(await repo.obtenerTodos());
  }
}

final gastosProvider =
    AsyncNotifierProvider<GastosNotifier, List<Gasto>>(GastosNotifier.new);

class CategoriasNotifier extends AsyncNotifier<List<Categoria>> {
  CategoriasRepository get _repo => ref.read(categoriasRepositoryProvider);

  @override
  Future<List<Categoria>> build() =>
      ref.watch(categoriasRepositoryProvider).obtenerTodas();

  Future<void> guardar(Categoria categoria) async {
    final repo = _repo;
    await repo.guardar(categoria);
    state = AsyncData(await repo.obtenerTodas());
  }

  Future<void> borrar(String id) async {
    final repo = _repo;
    await repo.borrar(id);
    state = AsyncData(await repo.obtenerTodas());
  }
}

final categoriasProvider =
    AsyncNotifierProvider<CategoriasNotifier, List<Categoria>>(
        CategoriasNotifier.new);

class PresupuestoNotifier extends AsyncNotifier<Presupuesto> {
  @override
  Future<Presupuesto> build() => ref.watch(presupuestoRepositoryProvider).obtener();

  Future<void> guardar(Presupuesto presupuesto) async {
    final repo = ref.read(presupuestoRepositoryProvider);
    await repo.guardar(presupuesto);
    state = AsyncData(await repo.obtener());
  }
}

final presupuestoProvider =
    AsyncNotifierProvider<PresupuestoNotifier, Presupuesto>(
        PresupuestoNotifier.new);