import 'package:hive_ce_flutter/hive_flutter.dart';

import '../../models/categoria.dart';
import '../../models/gasto.dart';
import '../../models/presupuesto.dart';
import '../repositorios.dart';
import 'almacen_local.dart';

/// Hive devuelve los mapas como Map<dynamic, dynamic>;
/// esto los convierte al tipo que esperan los modelos.
Map<String, dynamic> _comoMapa(Map datos) => Map<String, dynamic>.from(datos);

class GastosRepositoryLocal implements GastosRepository {
  Box<Map> get _caja => Hive.box<Map>(AlmacenLocal.cajaGastos);

  @override
  Future<List<Gasto>> obtenerTodos() async {
    final lista = _caja.values.map((m) => Gasto.fromMap(_comoMapa(m))).toList();
    lista.sort((a, b) => b.fecha.compareTo(a.fecha)); // más recientes primero
    return lista;
  }

  @override
  Future<void> guardar(Gasto gasto) => _caja.put(gasto.id, gasto.toMap());

  @override
  Future<void> borrar(String id) => _caja.delete(id);
}

class CategoriasRepositoryLocal implements CategoriasRepository {
  Box<Map> get _caja => Hive.box<Map>(AlmacenLocal.cajaCategorias);

  @override
  Future<List<Categoria>> obtenerTodas() async {
    final lista = _caja.values.map((m) => Categoria.fromMap(_comoMapa(m))).toList();
    // Primero las de serie, luego las del usuario, y cada grupo por nombre.
    lista.sort((a, b) {
      if (a.predeterminada != b.predeterminada) {
        return a.predeterminada ? -1 : 1;
      }
      return a.nombre.compareTo(b.nombre);
    });
    return lista;
  }

  @override
  Future<void> guardar(Categoria categoria) =>
      _caja.put(categoria.id, categoria.toMap());

  @override
  Future<void> borrar(String id) => _caja.delete(id);
}

class PresupuestoRepositoryLocal implements PresupuestoRepository {
  static const _clave = 'presupuesto';
  Box<Map> get _caja => Hive.box<Map>(AlmacenLocal.cajaAjustes);

  @override
  Future<Presupuesto> obtener() async {
    final datos = _caja.get(_clave);
    if (datos == null) return const Presupuesto();
    return Presupuesto.fromMap(_comoMapa(datos));
  }

  @override
  Future<void> guardar(Presupuesto presupuesto) =>
      _caja.put(_clave, presupuesto.toMap());
}
