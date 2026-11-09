import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app/theme.dart';

/// Abre un diálogo para escribir un importe.
///
/// Devuelve:
///  - los céntimos escritos (por ejemplo 120000 para 1.200 €),
///  - 0 si el usuario pulsa "Quitar límite",
///  - null si cancela.
Future<int?> pedirImporte(
  BuildContext context, {
  required String titulo,
  int inicial = 0,
  bool mostrarQuitar = false,
}) {
  return showDialog<int>(
    context: context,
    builder: (_) => _DialogoImporte(
      titulo: titulo,
      inicial: inicial,
      mostrarQuitar: mostrarQuitar,
    ),
  );
}

class _DialogoImporte extends StatefulWidget {
  const _DialogoImporte({
    required this.titulo,
    required this.inicial,
    required this.mostrarQuitar,
  });

  final String titulo;
  final int inicial;
  final bool mostrarQuitar;

  @override
  State<_DialogoImporte> createState() => _DialogoImporteState();
}

class _DialogoImporteState extends State<_DialogoImporte> {
  late final TextEditingController _controlador;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controlador = TextEditingController(
      text: widget.inicial > 0
          ? (widget.inicial / 100).toStringAsFixed(2).replaceAll('.', ',')
          : '',
    );
  }

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  void _aceptar() {
    final valor = double.tryParse(_controlador.text.trim().replaceAll(',', '.'));
    if (valor == null || valor <= 0) {
      setState(() => _error = 'Escribe un importe mayor que 0');
      return;
    }
    Navigator.pop(context, (valor * 100).round());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.titulo),
      content: TextField(
        controller: _controlador,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'^\d{0,7}([.,]\d{0,2})?')),
        ],
        onSubmitted: (_) => _aceptar(),
        style: AppTema.titulo(tamano: 24),
        decoration: InputDecoration(
          hintText: '0,00',
          suffixText: '€',
          errorText: _error,
        ),
      ),
      actions: [
        if (widget.mostrarQuitar)
          TextButton(
            onPressed: () => Navigator.pop(context, 0),
            style: TextButton.styleFrom(foregroundColor: AppColores.rojo),
            child: const Text('Quitar límite'),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          // El tema hace los FilledButton de ancho completo; aquí, en una fila
          // de botones, eso daría error, así que le ponemos un tamaño normal.
          style: FilledButton.styleFrom(minimumSize: const Size(88, 44)),
          onPressed: _aceptar,
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}