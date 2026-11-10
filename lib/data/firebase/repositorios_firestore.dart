import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/categoria.dart';
import '../../models/gasto.dart';
import '../../models/presupuesto.dart';
import '../repositorios.dart';

// Los mismos contratos que la versión local, pero guardando en Firestore.
//
// Estructura:
//   usuarios/{uid}/gastos/{id}
//   usuarios/{uid}/categorias/{id}
//   usuarios/{uid}/ajustes/presupuesto

DocumentReference<Map<String, dynamic>> _usuario(String uid) =>
    FirebaseFirestore.instance.collection('usuarios').doc(uid);

class GastosRepositoryFirestore implements GastosRepository {
  GastosRepositoryFirestore(this.uid);

  final String uid;

  CollectionReference<Map<String, dynamic>> get _coleccion =>
      _usuario(uid).collection('gastos');

  @override
  Future<List<Gasto>> obtenerTodos() async {
    final consulta = await _coleccion.orderBy('fecha', descending: true).get();
    return consulta.docs.map((d) => Gasto.fromMap(_fechaATexto(d.data()))).toList();
  }

  @override
  Future<void> guardar(Gasto gasto) {
    // En Firestore guardamos la fecha como Timestamp (su tipo de fecha),
    // así se puede ordenar y filtrar por ella.
    final datos = gasto.toMap()..['fecha'] = Timestamp.fromDate(gasto.fecha);
    return _coleccion.doc(gasto.id).set(datos);
  }

  @override
  Future<void> borrar(String id) => _coleccion.doc(id).delete();

  /// Al leer, pasamos el Timestamp al texto que espera Gasto.fromMap.
  Map<String, dynamic> _fechaATexto(Map<String, dynamic> datos) {
    final fecha = datos['fecha'];
    if (fecha is Timestamp) {
      return {...datos, 'fecha': fecha.toDate().toIso8601String()};
    }
    return datos;
  }
}

class CategoriasRepositoryFirestore implements CategoriasRepository {
  CategoriasRepositoryFirestore(this.uid);

  final String uid;

  CollectionReference<Map<String, dynamic>> get _coleccion =>
      _usuario(uid).collection('categorias');

  @override
  Future<List<Categoria>> obtenerTodas() async {
    final consulta = await _coleccion.get();

    // Usuario nuevo: le creamos las categorías de serie de una sola vez.
    if (consulta.docs.isEmpty) {
      final lote = FirebaseFirestore.instance.batch();
      for (final c in Categoria.predeterminadas) {
        lote.set(_coleccion.doc(c.id), c.toMap());
      }
      await lote.commit();
      return _ordenar(List.of(Categoria.predeterminadas));
    }

    return _ordenar(consulta.docs.map((d) => Categoria.fromMap(d.data())).toList());
  }

  @override
  Future<void> guardar(Categoria categoria) =>
      _coleccion.doc(categoria.id).set(categoria.toMap());

  @override
  Future<void> borrar(String id) => _coleccion.doc(id).delete();

  /// Primero las de serie, luego las del usuario, y cada grupo por nombre.
  List<Categoria> _ordenar(List<Categoria> lista) {
    lista.sort((a, b) {
      if (a.predeterminada != b.predeterminada) {
        return a.predeterminada ? -1 : 1;
      }
      return a.nombre.compareTo(b.nombre);
    });
    return lista;
  }
}

class PresupuestoRepositoryFirestore implements PresupuestoRepository {
  PresupuestoRepositoryFirestore(this.uid);

  final String uid;

  DocumentReference<Map<String, dynamic>> get _documento =>
      _usuario(uid).collection('ajustes').doc('presupuesto');

  @override
  Future<Presupuesto> obtener() async {
    final doc = await _documento.get();
    final datos = doc.data();
    return datos == null ? const Presupuesto() : Presupuesto.fromMap(datos);
  }

  @override
  Future<void> guardar(Presupuesto presupuesto) =>
      _documento.set(presupuesto.toMap());
}