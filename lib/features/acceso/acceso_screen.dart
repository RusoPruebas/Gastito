import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/sesion.dart';

/// Pantalla de acceso (la versión B del diseño): fondo verde con tarjetas
/// de muestra y un panel blanco que sube al elegir "Continuar con email".
class AccesoScreen extends ConsumerStatefulWidget {
  const AccesoScreen({super.key});

  @override
  ConsumerState<AccesoScreen> createState() => _AccesoScreenState();
}

class _AccesoScreenState extends ConsumerState<AccesoScreen> {
  bool _abierto = false; // ¿el panel está subido?
  bool _registro = false; // false = Iniciar sesión, true = Crear cuenta
  bool _ocultarClave = true;
  bool _cargando = false;

  final _nombre = TextEditingController();
  final _email = TextEditingController();
  final _clave = TextEditingController();

  String? _errorNombre;
  String? _errorEmail;
  String? _errorClave;

  @override
  void dispose() {
    _nombre.dispose();
    _email.dispose();
    _clave.dispose();
    super.dispose();
  }

  void _avisar(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mensaje)));
  }

  Future<void> _entrar() async {
    final nombre = _nombre.text.trim();
    final email = _email.text.trim();
    final clave = _clave.text;
    final emailValido = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);

    setState(() {
      _errorNombre = _registro && nombre.isEmpty ? 'Escribe tu nombre' : null;
      _errorEmail = emailValido ? null : 'Escribe un email válido';
      _errorClave = clave.isEmpty
          ? 'Escribe tu contraseña'
          : (_registro && clave.length < 8 ? 'Mínimo 8 caracteres' : null);
    });
    if (_errorNombre != null || _errorEmail != null || _errorClave != null) return;

    setState(() => _cargando = true);
    final sesion = ref.read(sesionProvider.notifier);
    try {
      if (_registro) {
        await sesion.registrar(nombre: nombre, email: email, clave: clave);
      } else {
        await sesion.entrar(email: email, clave: clave);
      }
      // No hace falta navegar: el router ve que hay sesión y te lleva a Inicio.
    } catch (error) {
      if (mounted) _avisar(mensajeErrorAuth(error));
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  Future<void> _recuperarClave() async {
    final email = _email.text.trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      setState(() => _errorEmail = 'Escribe tu email para recuperar la contraseña');
      return;
    }
    try {
      await ref.read(sesionProvider.notifier).recuperarClave(email);
      if (mounted) _avisar('Te hemos enviado un email para cambiar la contraseña');
    } catch (error) {
      if (mounted) _avisar(mensajeErrorAuth(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColores.verde,
      body: LayoutBuilder(
        builder: (context, limites) {
          final alto = limites.maxHeight;
          final altoCerrado = min(400.0, alto * 0.6);
          final altoAbierto = alto - 90;

          return Stack(
            children: [
              // Cabecera: nombre de la app y botón de idioma.
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 16, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Gastito',
                          style: AppTema.titulo(tamano: 22, color: Colors.white),
                        ),
                      ),
                      OutlinedButton(
                        onPressed: () => _avisar('El inglés llegará muy pronto'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Color(0x66FFFFFF)),
                          minimumSize: const Size(0, 40),
                        ),
                        child: const Text('ES / EN'),
                      ),
                    ],
                  ),
                ),
              ),

              // Tarjetas de muestra; se difuminan cuando sube el panel.
              Positioned(
                top: 100,
                left: 0,
                right: 0,
                child: AnimatedSlide(
                  offset: _abierto ? const Offset(0, -0.12) : Offset.zero,
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeOutCubic,
                  child: AnimatedOpacity(
                    opacity: _abierto ? 0.25 : 1,
                    duration: const Duration(milliseconds: 300),
                    child: const _TarjetasMuestra(),
                  ),
                ),
              ),

              // Panel blanco.
              Align(
                alignment: Alignment.bottomCenter,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeOutCubic,
                  height: _abierto ? altoAbierto : altoCerrado,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: AppColores.tarjeta,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                    boxShadow: [BoxShadow(color: Color(0x1F000000), blurRadius: 30, offset: Offset(0, -10))],
                  ),
                  child: SafeArea(
                    top: false,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: Container(
                              width: 40,
                              height: 5,
                              decoration: BoxDecoration(
                                color: AppColores.borde,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 250),
                            child: _abierto ? _formulario() : _bienvenida(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _bienvenida() {
    return Column(
      key: const ValueKey('bienvenida'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Tus gastos, apuntados solos',
          style: AppTema.titulo(tamano: 28).copyWith(height: 1.15),
        ),
        const SizedBox(height: 10),
        const Text(
          'Paga con el móvil como siempre y mira en qué se te va el dinero cada mes.',
          style: TextStyle(fontSize: 15, height: 1.5, color: AppColores.textoSuave),
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: () => _avisar('El acceso con Google llegará al conectar Firebase'),
          style: FilledButton.styleFrom(backgroundColor: AppColores.texto),
          child: const Text('Continuar con Google'),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => setState(() => _abierto = true),
          icon: const Icon(Icons.mail_outline),
          label: const Text('Continuar con email'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColores.texto,
            side: const BorderSide(color: AppColores.borde),
            minimumSize: const Size.fromHeight(56),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 14),
        const _TextoLegal(),
      ],
    );
  }

  Widget _formulario() {
    return Column(
      key: const ValueKey('formulario'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            IconButton(
              onPressed: () => setState(() => _abierto = false),
              icon: const Icon(Icons.expand_more),
              tooltip: 'Volver',
              style: IconButton.styleFrom(side: const BorderSide(color: AppColores.borde)),
            ),
            const SizedBox(width: 12),
            Text(
              _registro ? 'Crea tu cuenta' : 'Entra con tu email',
              style: AppTema.titulo(tamano: 22),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: false, label: Text('Iniciar sesión')),
            ButtonSegment(value: true, label: Text('Crear cuenta')),
          ],
          selected: {_registro},
          onSelectionChanged: (s) => setState(() {
            _registro = s.first;
            _errorNombre = _errorEmail = _errorClave = null;
          }),
        ),
        const SizedBox(height: 16),
        if (_registro) ...[
          TextField(
            controller: _nombre,
            textCapitalization: TextCapitalization.words,
            autofillHints: const [AutofillHints.givenName],
            decoration: InputDecoration(labelText: 'Nombre', errorText: _errorNombre),
          ),
          const SizedBox(height: 12),
        ],
        TextField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          decoration: InputDecoration(
            labelText: 'Email',
            hintText: 'tu@email.com',
            errorText: _errorEmail,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _clave,
          obscureText: _ocultarClave,
          autofillHints: [_registro ? AutofillHints.newPassword : AutofillHints.password],
          onSubmitted: (_) => _entrar(),
          decoration: InputDecoration(
            labelText: 'Contraseña',
            hintText: _registro ? 'Mínimo 8 caracteres' : null,
            errorText: _errorClave,
            suffixIcon: IconButton(
              icon: Icon(_ocultarClave ? Icons.visibility_outlined : Icons.visibility_off_outlined),
              tooltip: _ocultarClave ? 'Mostrar contraseña' : 'Ocultar contraseña',
              onPressed: () => setState(() => _ocultarClave = !_ocultarClave),
            ),
          ),
        ),
        if (!_registro)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _recuperarClave,
              child: const Text('¿Has olvidado la contraseña?'),
            ),
          )
        else
          const SizedBox(height: 16),
        FilledButton(
          onPressed: _cargando ? null : _entrar,
          child: _cargando
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
              : Text(_registro ? 'Crear cuenta' : 'Iniciar sesión'),
        ),
        const SizedBox(height: 14),
        const _TextoLegal(),
      ],
    );
  }
}

class _TextoLegal extends StatelessWidget {
  const _TextoLegal();

  @override
  Widget build(BuildContext context) {
    return const Text(
      'Al continuar aceptas los Términos y la Política de privacidad.',
      textAlign: TextAlign.center,
      style: TextStyle(fontSize: 12, height: 1.5, color: AppColores.textoSuave),
    );
  }
}

/// Las dos tarjetas inclinadas que enseñan cómo es la app por dentro.
class _TarjetasMuestra extends StatelessWidget {
  const _TarjetasMuestra();

  @override
  Widget build(BuildContext context) {
    const sombra = [BoxShadow(color: Color(0x2E000000), blurRadius: 40, offset: Offset(0, 18))];

    return ExcludeSemantics(
      // Son decorativas: los lectores de pantalla las saltan.
      child: Center(
        child: SizedBox(
          width: 320,
          height: 290,
          child: Stack(
            children: [
              Positioned(
                left: 0,
                top: 20,
                child: Transform.rotate(
                  angle: -0.07,
                  child: Container(
                    width: 270,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: sombra,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Gastado este mes', style: TextStyle(fontSize: 12, color: AppColores.textoSuave)),
                        const SizedBox(height: 6),
                        Text('742,35 €', style: AppTema.titulo(tamano: 30)),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: const LinearProgressIndicator(
                            value: 0.62,
                            minHeight: 8,
                            backgroundColor: AppColores.pista,
                            color: AppColores.verde,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Te quedan 457,65 €',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColores.verdeOscuro),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 0,
                top: 180,
                child: Transform.rotate(
                  angle: 0.05,
                  child: Container(
                    width: 236,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: sombra,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppColores.verdeClaro,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.bolt, color: AppColores.verde, size: 20),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Mercadona', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                              Text('Apuntado solo · 13:42', style: TextStyle(fontSize: 11, color: AppColores.textoSuave)),
                            ],
                          ),
                        ),
                        Text('−34,20 €', style: AppTema.titulo(tamano: 14)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}