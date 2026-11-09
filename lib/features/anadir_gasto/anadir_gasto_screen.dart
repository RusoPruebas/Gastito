import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/theme.dart';
import '../../data/generar_id.dart';
import '../../data/preferencias.dart';
import '../../data/providers.dart';
import '../../data/sugerir_categoria.dart';
import '../../models/categoria.dart';
import '../../models/gasto.dart';
import '../../widgets/icono_categoria.dart';
import '../categorias/editor_categoria.dart';

/// Formulario para crear un gasto nuevo o editar uno que ya existe.
class AnadirGastoScreen extends ConsumerStatefulWidget {
  const AnadirGastoScreen({super.key, this.gasto});

  /// Si viene un gasto, estamos editando. Si es null, creando uno nuevo.
  final Gasto? gasto;

  @override
  ConsumerState<AnadirGastoScreen> createState() => _AnadirGastoScreenState();
}

class _AnadirGastoScreenState extends ConsumerState<AnadirGastoScreen> {
  final _importe = TextEditingController();
  final _comercio = TextEditingController();
  final _nota = TextEditingController();

  late DateTime _fecha;
  String? _categoriaId;
  bool _categoriaElegidaAMano = false;
  MetodoPago _metodo = MetodoPago.tarjeta;
  bool _guardando = false;
  String? _errorImporte;

  bool get _editando => widget.gasto != null;

  @override
  void initState() {
    super.initState();
    final g = widget.gasto;
    if (g != null) {
      // Rellenamos el formulario con los datos del gasto que editamos.
      _importe.text = (g.centimos / 100).toStringAsFixed(2).replaceAll('.', ',');
      _comercio.text = g.comercio;
      _nota.text = g.nota;
      _fecha = g.fecha;
      _categoriaId = g.categoriaId;
      _categoriaElegidaAMano = true;
      _metodo = g.metodoPago;
    } else {
      _fecha = DateTime.now();
    }
  }

  @override
  void dispose() {
    _importe.dispose();
    _comercio.dispose();
    _nota.dispose();
    super.dispose();
  }

  /// "34,20" → 3420. Devuelve null si no es un importe válido.
  int? _leerCentimos() {
    final texto = _importe.text.trim().replaceAll(',', '.');
    final valor = double.tryParse(texto);
    if (valor == null || valor <= 0) return null;
    return (valor * 100).round();
  }

  void _alCambiarComercio(String texto) {
    // Si el usuario ya eligió categoría a mano, o ha desactivado la opción
    // en Registro automático, no se la cambiamos.
    if (_categoriaElegidaAMano || !ref.read(categorizarPorComercioProvider)) return;
    final sugerida = sugerirCategoria(texto);
    if (sugerida != null && sugerida != _categoriaId) {
      setState(() => _categoriaId = sugerida);
    }
  }

  Future<void> _elegirFecha() async {
    final elegida = await showDatePicker(
      context: context,
      initialDate: _fecha,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (elegida != null) {
      setState(() {
        // Mantenemos la hora que tenía; solo cambiamos el día.
        _fecha = DateTime(elegida.year, elegida.month, elegida.day,
            _fecha.hour, _fecha.minute);
      });
    }
  }

  String _textoFecha(DateTime f) {
    final hoy = DateTime.now();
    final ayer = hoy.subtract(const Duration(days: 1));
    bool mismoDia(DateTime a, DateTime b) =>
        a.year == b.year && a.month == b.month && a.day == b.day;

    final fecha = DateFormat('d MMM y', 'es').format(f);
    if (mismoDia(f, hoy)) return 'Hoy, $fecha';
    if (mismoDia(f, ayer)) return 'Ayer, $fecha';
    return fecha;
  }

  void _avisar(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mensaje)));
  }

  Future<void> _guardar() async {
    final centimos = _leerCentimos();
    if (centimos == null) {
      setState(() => _errorImporte = 'Escribe un importe mayor que 0');
      return;
    }
    if (_categoriaId == null) {
      _avisar('Elige una categoría');
      return;
    }

    setState(() => _guardando = true);

    final comercio = _comercio.text.trim().isEmpty ? 'Sin comercio' : _comercio.text.trim();
    final base = widget.gasto ??
        Gasto(
          id: generarId(),
          centimos: centimos,
          comercio: comercio,
          categoriaId: _categoriaId!,
          fecha: _fecha,
        );
    final gasto = base.copyWith(
      centimos: centimos,
      comercio: comercio,
      categoriaId: _categoriaId,
      fecha: _fecha,
      nota: _nota.text.trim(),
      metodoPago: _metodo,
    );

    try {
      await ref.read(gastosProvider.notifier).guardar(gasto);
    } catch (error) {
      // Si algo falla, lo enseñamos en vez de quedarnos colgados.
      if (!mounted) return;
      setState(() => _guardando = false);
      _avisar('No se pudo guardar: $error');
      return;
    }

    if (!mounted) return;
    final mensajero = ScaffoldMessenger.of(context);
    context.pop();
    mensajero.showSnackBar(
      SnackBar(content: Text(_editando ? 'Gasto actualizado' : 'Gasto guardado')),
    );
  }

  Future<void> _borrar() async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Borrar este gasto?'),
        content: const Text('No se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColores.rojo),
            child: const Text('Borrar'),
          ),
        ],
      ),
    );
    if (confirmado != true) return;

    await ref.read(gastosProvider.notifier).borrar(widget.gasto!.id);
    if (!mounted) return;
    final mensajero = ScaffoldMessenger.of(context);
    context.pop();
    mensajero.showSnackBar(const SnackBar(content: Text('Gasto borrado')));
  }

  @override
  Widget build(BuildContext context) {
    final categorias = ref.watch(categoriasProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          tooltip: 'Cerrar',
          onPressed: () => context.pop(),
        ),
        title: Text(_editando ? 'Editar gasto' : 'Nuevo gasto'),
        actions: [
          if (_editando)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Borrar gasto',
              onPressed: _borrar,
            ),
        ],
      ),
      body: categorias.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
        data: (lista) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            _campoImporte(),
            const SizedBox(height: 20),
            _tarjetaDatos(),
            const SizedBox(height: 24),
            _selectorCategoria(lista),
            const SizedBox(height: 24),
            _selectorMetodo(),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: FilledButton(
            onPressed: _guardando ? null : _guardar,
            child: _guardando
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : Text(_editando ? 'Guardar cambios' : 'Guardar gasto'),
          ),
        ),
      ),
    );
  }

  Widget _campoImporte() {
    return Column(
      children: [
        const Text(
          'Importe',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColores.textoSuave),
        ),
        TextField(
          controller: _importe,
          autofocus: !_editando,
          textAlign: TextAlign.center,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          // Solo números y, como mucho, 2 decimales con coma o punto.
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'^\d{0,7}([.,]\d{0,2})?')),
          ],
          style: AppTema.titulo(tamano: 52),
          onChanged: (_) {
            if (_errorImporte != null) setState(() => _errorImporte = null);
          },
          decoration: InputDecoration(
            hintText: '0,00',
            hintStyle: AppTema.titulo(tamano: 52, color: AppColores.borde),
            suffixText: '€',
            suffixStyle: AppTema.titulo(tamano: 32, color: AppColores.textoSuave),
            filled: false,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            errorText: _errorImporte,
          ),
        ),
      ],
    );
  }

  Widget _tarjetaDatos() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            _Fila(
              etiqueta: 'Comercio',
              child: TextField(
                controller: _comercio,
                onChanged: _alCambiarComercio,
                textCapitalization: TextCapitalization.sentences,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                decoration: const InputDecoration.collapsed(
                  hintText: 'Mercadona, bar, gasolinera…',
                ),
              ),
            ),
            const Divider(height: 1, color: AppColores.borde),
            _Fila(
              etiqueta: 'Fecha',
              child: InkWell(
                onTap: _elegirFecha,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _textoFecha(_fecha),
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                      ),
                    ),
                    const Icon(Icons.calendar_today_outlined, size: 18, color: AppColores.textoSuave),
                  ],
                ),
              ),
            ),
            const Divider(height: 1, color: AppColores.borde),
            _Fila(
              etiqueta: 'Nota',
              child: TextField(
                controller: _nota,
                textCapitalization: TextCapitalization.sentences,
                style: const TextStyle(fontSize: 15),
                decoration: const InputDecoration.collapsed(hintText: 'Opcional'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _selectorCategoria(List<Categoria> lista) {
    final sugerida = !_categoriaElegidaAMano && _categoriaId != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text('Categoría', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            const Spacer(),
            if (sugerida)
              const Text(
                'Sugerida por el comercio',
                style: TextStyle(fontSize: 12, color: AppColores.textoSuave),
              ),
          ],
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 4,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 0.95,
          children: [
            for (final c in lista)
              _BotonCategoria(
                categoria: c,
                seleccionada: c.id == _categoriaId,
                alPulsar: () => setState(() {
                  _categoriaId = c.id;
                  _categoriaElegidaAMano = true;
                }),
              ),
            _BotonNuevaCategoria(
              alPulsar: () async {
                // Crea la categoría y la deja elegida directamente.
                final nueva = await abrirEditorCategoria(context);
                if (nueva != null) {
                  setState(() {
                    _categoriaId = nueva.id;
                    _categoriaElegidaAMano = true;
                  });
                }
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _selectorMetodo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Método de pago', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<MetodoPago>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: MetodoPago.tarjeta, label: Text('Tarjeta'), icon: Icon(Icons.credit_card)),
              ButtonSegment(value: MetodoPago.efectivo, label: Text('Efectivo'), icon: Icon(Icons.payments_outlined)),
              ButtonSegment(value: MetodoPago.bizum, label: Text('Bizum'), icon: Icon(Icons.phone_iphone)),
            ],
            selected: {_metodo},
            onSelectionChanged: (seleccion) => setState(() => _metodo = seleccion.first),
          ),
        ),
      ],
    );
  }
}

/// Una fila de la tarjeta: etiqueta a la izquierda y el campo a la derecha.
class _Fila extends StatelessWidget {
  const _Fila({required this.etiqueta, required this.child});

  final String etiqueta;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Row(
        children: [
          SizedBox(
            width: 84,
            child: Text(etiqueta, style: const TextStyle(fontSize: 14, color: AppColores.textoSuave)),
          ),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _BotonCategoria extends StatelessWidget {
  const _BotonCategoria({
    required this.categoria,
    required this.seleccionada,
    required this.alPulsar,
  });

  final Categoria categoria;
  final bool seleccionada;
  final VoidCallback alPulsar;

  @override
  Widget build(BuildContext context) {
    final forma = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(
        color: seleccionada ? categoria.colorUi : AppColores.borde,
        width: seleccionada ? 2 : 1,
      ),
    );

    return Semantics(
      selected: seleccionada,
      button: true,
      child: Material(
        color: seleccionada ? categoria.colorUi.withValues(alpha: 0.12) : AppColores.tarjeta,
        shape: forma,
        child: InkWell(
          customBorder: forma,
          onTap: alPulsar,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(iconoDeCategoria(categoria.icono), color: categoria.colorUi, size: 24),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  categoria.nombre,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: seleccionada ? FontWeight.w600 : FontWeight.w500,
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

class _BotonNuevaCategoria extends StatelessWidget {
  const _BotonNuevaCategoria({required this.alPulsar});

  final VoidCallback alPulsar;

  @override
  Widget build(BuildContext context) {
    final forma = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: AppColores.borde),
    );

    return Material(
      color: Colors.transparent,
      shape: forma,
      child: InkWell(
        customBorder: forma,
        onTap: alPulsar,
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add, color: AppColores.textoSuave, size: 24),
            SizedBox(height: 6),
            Text('Nueva', style: TextStyle(fontSize: 12, color: AppColores.textoSuave)),
          ],
        ),
      ),
    );
  }
}