import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Los datos del usuario que necesita la app.
class Sesion {
  const Sesion({required this.uid, required this.nombre, required this.email});

  final String uid; // identificador único que da Firebase
  final String nombre;
  final String email;
}

/// Convierte el usuario de Firebase en nuestra Sesion.
Sesion? _sesionDe(User? usuario) {
  if (usuario == null) return null;
  final email = usuario.email ?? '';
  final nombre = usuario.displayName?.trim() ?? '';

  return Sesion(
    uid: usuario.uid,
    // Si no tiene nombre, usamos lo que va antes de la @ del email.
    nombre: nombre.isNotEmpty ? nombre : _nombreDesdeEmail(email),
    email: email,
  );
}

String _nombreDesdeEmail(String email) {
  final parte = email.split('@').first;
  return parte.isEmpty ? '' : parte[0].toUpperCase() + parte.substring(1);
}

/// La sesión, ahora con Firebase Authentication.
/// Escucha a Firebase, así que se actualiza sola al entrar o salir.
class SesionNotifier extends Notifier<Sesion?> {
  FirebaseAuth get _auth => FirebaseAuth.instance;

  @override
  Sesion? build() {
    final suscripcion = _auth.userChanges().listen((u) => state = _sesionDe(u));
    ref.onDispose(suscripcion.cancel);
    return _sesionDe(_auth.currentUser);
  }

  Future<void> registrar({
    required String nombre,
    required String email,
    required String clave,
  }) async {
    final credencial = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: clave,
    );
    await credencial.user?.updateDisplayName(nombre);
    await credencial.user?.reload();
    state = _sesionDe(_auth.currentUser);
  }

  Future<void> entrar({required String email, required String clave}) =>
      _auth.signInWithEmailAndPassword(email: email, password: clave);

  Future<void> recuperarClave(String email) async {
    await _auth.setLanguageCode('es'); // el email de recuperación, en español
    await _auth.sendPasswordResetEmail(email: email);
  }

  Future<void> cerrar() => _auth.signOut();
}

final sesionProvider = NotifierProvider<SesionNotifier, Sesion?>(SesionNotifier.new);

/// Traduce los errores de Firebase a mensajes que entienda cualquiera.
String mensajeErrorAuth(Object error) {
  if (error is! FirebaseAuthException) return 'Algo ha fallado. Inténtalo de nuevo.';

  return switch (error.code) {
    'email-already-in-use' => 'Ya hay una cuenta con ese email. Prueba a iniciar sesión.',
    'invalid-email' => 'El email no es válido.',
    'weak-password' => 'La contraseña es demasiado débil.',
    'user-not-found' || 'wrong-password' || 'invalid-credential' => 'Email o contraseña incorrectos.',
    'user-disabled' => 'Esta cuenta está desactivada.',
    'too-many-requests' => 'Demasiados intentos. Espera un poco y vuelve a probar.',
    'network-request-failed' => 'Sin conexión. Revisa tu internet.',
    'operation-not-allowed' => 'Este método de acceso no está activado en Firebase.',
    _ => 'No se ha podido completar (${error.code}).',
  };
}