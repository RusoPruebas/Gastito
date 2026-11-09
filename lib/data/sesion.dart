import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import 'local/almacen_local.dart';

// ⚠️ PROVISIONAL: esto simula una sesión guardando el nombre y el email
// en el propio dispositivo. NO comprueba contraseñas.
// Cuando conectemos Firebase, lo sustituiremos por Firebase Authentication.

class Sesion {
  const Sesion({required this.nombre, required this.email});

  final String nombre;
  final String email;

  Map<String, dynamic> toMap() => {'nombre': nombre, 'email': email};

  factory Sesion.fromMap(Map<String, dynamic> m) =>
      Sesion(nombre: m['nombre'] as String, email: m['email'] as String);
}

class SesionNotifier extends Notifier<Sesion?> {
  static const _clave = 'sesion';

  static Box<Map> get _caja => Hive.box<Map>(AlmacenLocal.cajaAjustes);

  /// Lo usa el router para saber si dejarte pasar o mandarte al acceso.
  static bool haySesionGuardada() => _caja.containsKey(_clave);

  @override
  Sesion? build() {
    final datos = _caja.get(_clave);
    if (datos == null) return null;
    return Sesion.fromMap(Map<String, dynamic>.from(datos));
  }

  Future<void> iniciar(Sesion sesion) async {
    await _caja.put(_clave, sesion.toMap());
    state = sesion;
  }

  Future<void> cerrar() async {
    await _caja.delete(_clave);
    state = null;
  }
}

final sesionProvider = NotifierProvider<SesionNotifier, Sesion?>(SesionNotifier.new);