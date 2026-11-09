import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/generar_id.dart';
import '../../data/providers.dart';
import '../../models/categoria.dart';
import '../../widgets/icono_categoria.dart';

/// Colores que se pueden elegir para una categoría.
const coloresDisponibles = [
  0xFF1D7A4F, // verde
  0xFF2257C9, // azul
  0xFFC77700, // ámbar
  0xFF6D3FC9, // morado
  0xFFB8256B, // rosa
  0xFF0B7285, // turquesa
  0xFFB4530A, // naranja
  0xFF5E646C, // gris
];

/// Abre el panel para crear una categoría (o editarla si se pasa una).
/// Devuelve la categoría guardada, o null si se cierra sin guardar.
Future<Categoria?> abrirEditorCategoria(BuildContext context, {Categoria? categoria}) {
  return showModalBottomSheet<Categoria>(
    context: context,
    isScrollControlled: true, // para que suba con el teclado
    showDragHandle: true,
    builder: (_) => _EditorCategoria(categoria: categoria),
  );
}

class _EditorCategoria extends ConsumerStatefulWidget {
  const _EditorCategoria({this.categoria});

  final Categoria? categoria;

  @override
  ConsumerState<_EditorCategoria> createState() => _EditorCategoriaState();
}

class _EditorCategoriaState extends ConsumerState<_EditorCategoria> {
  late final TextEditingController _nombre;
  late int _color;
  late String _icono;
  String? _error;
  bool _guardando = false;

  bool get _editando => widget.categoria != null;

  @override
  void initState() {
    super.initState();
    final c = widget.categoria;
    _nombre = TextEditingController(text: c?.nombre ?? '');
    _color = c?.color ?? coloresDisponibles.first;
    _icono = c?.icono ?? 'mascotas';
  }

  @override
  void dispose() {
    _nombre.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    final nombre = _nombre.text.trim();
    if (nombre.isEmpty) {
      setState(() => _error = 'Ponle un nombre');
      return;
    }

    final existentes = ref.read(categoriasProvider).value ?? const <Categoria>[];
    final repetido = existentes.any((c) =>
        c.id != widget.categoria?.id && c.nombre.toLowerCase() == nombre.toLowerCase());
    if (repetido) {
      setState(() => _error = 'Ya tienes una categoría con ese nombre');
      return;
    }

    setState(() => _guardando = true);
    final categoria = widget.categoria?.copyWith(nombre: nombre, icono: _icono, color: _color) ??
        Categoria(id: generarId(), nombre: nombre, icono: _icono, color: _color);

    await ref.read(categoriasProvider.notifier).guardar(categoria);
    if (mounted) Navigator.pop(context, categoria);
  }

  @override
  Widget build(BuildContext context) {
    // Una categoría "de mentira" solo para enseñar cómo va quedando.
    final vistaPrevia = Categoria(
      id: '',
      nombre: _nombre.text,
      icono: _icono,
      color: _color,
    );

    return Padding(
      // Deja sitio al teclado cuando aparece.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                IconoCategoria(categoria: vistaPrevia, tamano: 48),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _editando ? 'Editar categoría' : 'Nueva categoría',
                    style: AppTema.titulo(tamano: 20),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _nombre,
              autofocus: !_editando,
              maxLength: 20,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) => setState(() => _error = null),
              decoration: InputDecoration(labelText: 'Nombre', errorText: _error),
            ),
            const SizedBox(height: 8),
            const Text('Color', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (var i = 0; i < coloresDisponibles.length; i++)
                  _MuestraColor(
                    color: Color(coloresDisponibles[i]),
                    etiqueta: 'Color ${i + 1}',
                    seleccionado: coloresDisponibles[i] == _color,
                    alPulsar: () => setState(() => _color = coloresDisponibles[i]),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            const Text('Icono', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            GridView.count(
              crossAxisCount: 6,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              children: [
                for (final icono in iconosDisponibles)
                  _BotonIcono(
                    icono: icono,
                    color: Color(_color),
                    seleccionado: icono == _icono,
                    alPulsar: () => setState(() => _icono = icono),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _guardando ? null : _guardar,
              child: Text(_editando ? 'Guardar cambios' : 'Crear categoría'),
            ),
          ],
        ),
      ),
    );
  }
}

class _MuestraColor extends StatelessWidget {
  const _MuestraColor({
    required this.color,
    required this.etiqueta,
    required this.seleccionado,
    required this.alPulsar,
  });

  final Color color;
  final String etiqueta;
  final bool seleccionado;
  final VoidCallback alPulsar;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: etiqueta,
      selected: seleccionado,
      button: true,
      child: InkWell(
        onTap: alPulsar,
        customBorder: const CircleBorder(),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(
              color: seleccionado ? AppColores.texto : Colors.transparent,
              width: 3,
            ),
          ),
          child: seleccionado ? const Icon(Icons.check, color: Colors.white, size: 20) : null,
        ),
      ),
    );
  }
}

class _BotonIcono extends StatelessWidget {
  const _BotonIcono({
    required this.icono,
    required this.color,
    required this.seleccionado,
    required this.alPulsar,
  });

  final String icono;
  final Color color;
  final bool seleccionado;
  final VoidCallback alPulsar;

  @override
  Widget build(BuildContext context) {
    final forma = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: BorderSide(
        color: seleccionado ? color : AppColores.borde,
        width: seleccionado ? 2 : 1,
      ),
    );

    return Semantics(
      label: 'Icono $icono',
      selected: seleccionado,
      button: true,
      child: Material(
        color: seleccionado ? color.withValues(alpha: 0.12) : AppColores.tarjeta,
        shape: forma,
        child: InkWell(
          customBorder: forma,
          onTap: alPulsar,
          child: Icon(
            iconoDeCategoria(icono),
            color: seleccionado ? color : AppColores.textoSuave,
          ),
        ),
      ),
    );
  }
}