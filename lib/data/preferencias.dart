import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import 'local/almacen_local.dart';

/// Si está activado, el formulario elige la categoría según el comercio
/// (Mercadona → Comida, Repsol → Transporte…).
class CategorizarPorComercioNotifier extends Notifier<bool> {
  static const _clave = 'preferencias';

  Box<Map> get _caja => Hive.box<Map>(AlmacenLocal.cajaAjustes);

  @override
  bool build() {
    final datos = _caja.get(_clave);
    return datos?['categorizarPorComercio'] as bool? ?? true; // activado por defecto
  }

  Future<void> cambiar(bool activado) async {
    final datos = Map<String, dynamic>.from(_caja.get(_clave) ?? const {});
    datos['categorizarPorComercio'] = activado;
    await _caja.put(_clave, datos);
    state = activado;
  }
}

final categorizarPorComercioProvider =
    NotifierProvider<CategorizarPorComercioNotifier, bool>(
        CategorizarPorComercioNotifier.new);