import 'package:hive_ce_flutter/hive_flutter.dart';

import '../../models/categoria.dart';

/// Prepara Hive, la "base de datos" local.
/// En el móvil guarda en archivos; en la web, en el almacenamiento del navegador.
class AlmacenLocal {
  AlmacenLocal._();

  // Cada "caja" (box) es como una tabla.
  static const cajaGastos = 'gastos';
  static const cajaCategorias = 'categorias';
  static const cajaAjustes = 'ajustes';

  /// Se llama una vez al arrancar la app, antes de mostrar nada.
  static Future<void> iniciar() async {
    await Hive.initFlutter();
    await Hive.openBox<Map>(cajaGastos);
    final categorias = await Hive.openBox<Map>(cajaCategorias);
    await Hive.openBox<Map>(cajaAjustes);

    // La primera vez, metemos las categorías que vienen de serie.
    if (categorias.isEmpty) {
      for (final c in Categoria.predeterminadas) {
        await categorias.put(c.id, c.toMap());
      }
    }
  }
}
