import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/formato.dart';
import '../../app/theme.dart';
import '../../data/providers.dart';
import '../../models/categoria.dart';
import '../../models/gasto.dart';
import '../../widgets/fila_gasto.dart';
import '../../widgets/icono_categoria.dart';

/// Filtro por cómo se apuntó el gasto.
enum _Origen { todos, automaticos, manuales }

class MovimientosScreen extends ConsumerStatefulWidget {
  const MovimientosScreen({super.key});

  @override
  ConsumerState<MovimientosScreen> createState() => _MovimientosScreenState();
}

class _MovimientosScreenState extends ConsumerState<MovimientosScreen> {
  final _buscador = TextEditingController();
  String _texto = '';
  _Origen _origen = _Origen.todos;
  String? _categoriaId;
  DateTime _mes = DateTime(DateTime.now().year, DateTime.now().month);

  @override
  void dispose() {
    _buscador.dispose();
    super.dispose();
  }

  bool get _esMesActual {
    final ahora = DateTime.now();
    return _mes.year == ahora.year && _mes.month == ahora.month;
  }

  bool get _hayFiltros =>
      _texto.isNotEmpty || _origen != _Origen.todos || _categoriaId != null;

  void _cambiarMes(int cuantos) {
    // DateTime se encarga solo de pasar de diciembre a enero, etc.
    setState(() => _mes = DateTime(_mes.year, _mes.month + cuantos));
  }

  void _quitarFiltros() {
    _buscador.clear();
    setState(() {
      _texto = '';
      _origen = _Origen.todos;
      _categoriaId = null;
    });
  }

  /// Se queda solo con los gastos del mes elegido que pasan los filtros.
  List<Gasto> _filtrar(List<Gasto> todos) {
    final texto = _texto.toLowerCase().trim();

    return todos.where((g) {
      if (g.fecha.year != _mes.year || g.fecha.month != _mes.month) return false;
      if (_origen == _Origen.automaticos && !g.automatico) return false;
      if (_origen == _Origen.manuales && g.automatico) return false;
      if (_categoriaId != null && g.categoriaId != _categoriaId) return false;
      if (texto.isNotEmpty &&
          !g.comercio.toLowerCase().contains(texto) &&
          !g.nota.toLowerCase().contains(texto)) {
        return false;
      }
      return true;
    }).toList();
  }

  Future<void> _elegirCategoria(List<Categoria> categorias) async {
    final elegida = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final c in categorias)
              ListTile(
                leading: IconoCategoria(categoria: c, tamano: 36),
                title: Text(c.nombre),
                trailing: c.id == _categoriaId
                    ? const Icon(Icons.check, color: AppColores.verde)
                    : null,
                onTap: () => Navigator.pop(context, c.id),
              ),
          ],
        ),
      ),
    );
    if (elegida != null) setState(() => _categoriaId = elegida);
  }

  @override
  Widget build(BuildContext context) {
    final gastos = ref.watch(gastosProvider);
    final categorias = ref.watch(categoriasProvider).value ?? const <Categoria>[];
    final porId = {for (final c in categorias) c.id: c};

    return SafeArea(
      child: gastos.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
        data: (lista) {
          final filtrados = _filtrar(lista);
          final grupos = _agruparPorDia(filtrados);
          final total = filtrados.fold<int>(0, (suma, g) => suma + g.centimos);

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            children: [
              Text('Movimientos', style: AppTema.titulo()),
              const SizedBox(height: 12),
              _selectorMes(),
              const SizedBox(height: 12),
              _campoBuscar(),
              const SizedBox(height: 12),
              _chips(categorias, porId),
              const SizedBox(height: 16),
              if (filtrados.isEmpty)
                _vacio()
              else ...[
                Text(
                  '${filtrados.length} ${filtrados.length == 1 ? 'gasto' : 'gastos'} · '
                  '−${formatearEuros(total)}',
                  style: const TextStyle(fontSize: 13, color: AppColores.textoSuave),
                ),
                const SizedBox(height: 8),
                for (final grupo in grupos) ...[
                  _CabeceraDia(dia: grupo.dia, total: grupo.total),
                  for (final g in grupo.gastos)
                    FilaGasto(
                      gasto: g,
                      categoria: porId[g.categoriaId],
                      alPulsar: () => context.push('/anadir', extra: g),
                    ),
                  const SizedBox(height: 8),
                ],
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _selectorMes() {
    final nombre = DateFormat('MMMM y', 'es').format(_mes);

    return Container(
      decoration: BoxDecoration(
        color: AppColores.tarjeta,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColores.borde),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            tooltip: 'Mes anterior',
            onPressed: () => _cambiarMes(-1),
          ),
          Expanded(
            child: Center(
              child: Text(
                _capitalizar(nombre),
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            tooltip: 'Mes siguiente',
            // No dejamos ir a meses futuros.
            onPressed: _esMesActual ? null : () => _cambiarMes(1),
          ),
        ],
      ),
    );
  }

  Widget _campoBuscar() {
    return TextField(
      controller: _buscador,
      onChanged: (texto) => setState(() => _texto = texto),
      decoration: InputDecoration(
        hintText: 'Buscar comercio o nota',
        prefixIcon: const Icon(Icons.search, color: AppColores.textoSuave),
        suffixIcon: _texto.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.close),
                tooltip: 'Borrar búsqueda',
                onPressed: () {
                  _buscador.clear();
                  setState(() => _texto = '');
                },
              ),
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
      ),
    );
  }

  Widget _chips(List<Categoria> categorias, Map<String, Categoria> porId) {
    final categoria = _categoriaId == null ? null : porId[_categoriaId];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _Chip(
          texto: 'Todos',
          seleccionado: _origen == _Origen.todos,
          alPulsar: () => setState(() => _origen = _Origen.todos),
        ),
        _Chip(
          texto: 'Automáticos',
          seleccionado: _origen == _Origen.automaticos,
          alPulsar: () => setState(() => _origen = _Origen.automaticos),
        ),
        _Chip(
          texto: 'Manuales',
          seleccionado: _origen == _Origen.manuales,
          alPulsar: () => setState(() => _origen = _Origen.manuales),
        ),
        _Chip(
          texto: categoria?.nombre ?? 'Categoría',
          seleccionado: categoria != null,
          // Con categoría elegida, la X la quita; si no, se abre la lista.
          icono: categoria != null ? Icons.close : Icons.expand_more,
          alPulsar: categoria != null
              ? () => setState(() => _categoriaId = null)
              : () => _elegirCategoria(categorias),
        ),
      ],
    );
  }

  Widget _vacio() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          const Icon(Icons.receipt_long_outlined, size: 40, color: AppColores.textoSuave),
          const SizedBox(height: 12),
          Text(
            _hayFiltros
                ? 'Ningún gasto coincide con los filtros.'
                : 'No hay gastos en este mes.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColores.textoSuave),
          ),
          if (_hayFiltros)
            TextButton(onPressed: _quitarFiltros, child: const Text('Quitar filtros')),
        ],
      ),
    );
  }
}

// ─── Agrupar por día ──────────────────────────────────────────────────

class _GrupoDia {
  _GrupoDia(this.dia);

  final DateTime dia;
  final gastos = <Gasto>[];

  int get total => gastos.fold<int>(0, (suma, g) => suma + g.centimos);
}

/// Los gastos ya llegan ordenados del más reciente al más antiguo,
/// así que basta con ir abriendo un grupo nuevo cada vez que cambia el día.
List<_GrupoDia> _agruparPorDia(List<Gasto> gastos) {
  final grupos = <_GrupoDia>[];
  for (final g in gastos) {
    final dia = DateTime(g.fecha.year, g.fecha.month, g.fecha.day);
    if (grupos.isEmpty || grupos.last.dia != dia) {
      grupos.add(_GrupoDia(dia));
    }
    grupos.last.gastos.add(g);
  }
  return grupos;
}

class _CabeceraDia extends StatelessWidget {
  const _CabeceraDia({required this.dia, required this.total});

  final DateTime dia;
  final int total;

  String _etiqueta() {
    final ahora = DateTime.now();
    final hoy = DateTime(ahora.year, ahora.month, ahora.day);
    // Redondeamos por si un cambio de hora hace que un día dure 23 o 25 horas.
    final diasAtras = (hoy.difference(dia).inHours / 24).round();
    final fecha = DateFormat('d MMM', 'es').format(dia);

    if (diasAtras == 0) return 'HOY · $fecha'.toUpperCase();
    if (diasAtras == 1) return 'AYER · $fecha'.toUpperCase();
    return '${DateFormat('EEEE', 'es').format(dia)} · $fecha'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    const estilo = TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: AppColores.textoSuave,
      letterSpacing: 0.3,
    );

    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 2),
      child: Row(
        children: [
          Expanded(child: Text(_etiqueta(), style: estilo)),
          Text('−${formatearEuros(total)}', style: estilo),
        ],
      ),
    );
  }
}

// ─── Chip de filtro ───────────────────────────────────────────────────

class _Chip extends StatelessWidget {
  const _Chip({
    required this.texto,
    required this.seleccionado,
    required this.alPulsar,
    this.icono,
  });

  final String texto;
  final bool seleccionado;
  final VoidCallback alPulsar;
  final IconData? icono;

  @override
  Widget build(BuildContext context) {
    final colorTexto = seleccionado ? Colors.white : AppColores.texto;
    final forma = StadiumBorder(
      side: BorderSide(color: seleccionado ? AppColores.texto : AppColores.borde),
    );

    return Semantics(
      selected: seleccionado,
      button: true,
      child: Material(
        color: seleccionado ? AppColores.texto : AppColores.tarjeta,
        shape: forma,
        child: InkWell(
          customBorder: forma,
          onTap: alPulsar,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  texto,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: seleccionado ? FontWeight.w600 : FontWeight.w500,
                    color: colorTexto,
                  ),
                ),
                if (icono != null) ...[
                  const SizedBox(width: 4),
                  Icon(icono, size: 16, color: colorTexto),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String _capitalizar(String texto) =>
    texto.isEmpty ? texto : texto[0].toUpperCase() + texto.substring(1);