import '../models/categoria.dart';
import '../models/gasto.dart';
import '../models/presupuesto.dart';

// Estos son los "contratos": dicen QUÉ se puede hacer con los datos,
// pero no CÓMO ni DÓNDE se guardan.
//
// Hoy los cumple la versión local (carpeta data/local).
// Mañana haremos una versión Supabase que cumpla los mismos contratos,
// y las pantallas no tendrán que cambiar nada.
//
// Todo devuelve Future (es asíncrono) aunque Hive sea instantáneo,
// porque Supabase sí tardará: así ya está preparado.

abstract class GastosRepository {
  Future<List<Gasto>> obtenerTodos();
  Future<void> guardar(Gasto gasto); // crea o actualiza
  Future<void> borrar(String id);
}

abstract class CategoriasRepository {
  Future<List<Categoria>> obtenerTodas();
  Future<void> guardar(Categoria categoria);
  Future<void> borrar(String id);
}

abstract class PresupuestoRepository {
  Future<Presupuesto> obtener();
  Future<void> guardar(Presupuesto presupuesto);
}
