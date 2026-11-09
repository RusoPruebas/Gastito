import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/preferencias.dart';

/// Explica cómo activar el registro automático en iPhone y Android.
/// De momento es informativa: funcionará cuando conectemos Firebase.
class AutomaticoScreen extends ConsumerWidget {
  const AutomaticoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categorizar = ref.watch(categorizarPorComercioProvider);

    void proximamente() {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Estará disponible cuando conectemos la nube')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Registro automático')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColores.pista,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: AppColores.textoSuave,
                  child: Icon(Icons.bolt, color: Colors.white),
                ),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Aún no está activo', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                      SizedBox(height: 2),
                      Text(
                        'Necesita la sincronización en la nube, que llegará muy pronto.',
                        style: TextStyle(fontSize: 13, color: AppColores.textoSuave),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Cada vez que pagues con el móvil, Gastito apuntará el importe y el comercio '
            'por ti. Solo hay que configurarlo una vez.',
            style: TextStyle(fontSize: 14, height: 1.5, color: AppColores.textoSuave),
          ),
          const SizedBox(height: 16),
          _TarjetaPlataforma(
            icono: Icons.phone_iphone,
            titulo: 'iPhone · Apple Pay',
            pasos: const [
              'Instala el atajo de Gastito.',
              'En Atajos › Automatización, elige «Transacción».',
              'Selecciona tus tarjetas y el atajo de Gastito.',
            ],
            textoBoton: 'Instalar atajo',
            botonOscuro: true,
            alPulsar: proximamente,
          ),
          const SizedBox(height: 16),
          _TarjetaPlataforma(
            icono: Icons.phone_android,
            titulo: 'Android · Google Wallet',
            pasos: const [
              'Instala MacroDroid desde Google Play.',
              'Importa la macro de Gastito.',
              'Dale permiso para leer notificaciones.',
            ],
            textoBoton: 'Descargar macro',
            botonOscuro: false,
            alPulsar: proximamente,
          ),
          const SizedBox(height: 16),
          Card(
            child: SwitchListTile(
              title: const Text('Categorizar por comercio'),
              subtitle: const Text('Mercadona → Comida, Repsol → Transporte'),
              value: categorizar,
              onChanged: (v) => ref.read(categorizarPorComercioProvider.notifier).cambiar(v),
            ),
          ),
        ],
      ),
    );
  }
}

class _TarjetaPlataforma extends StatelessWidget {
  const _TarjetaPlataforma({
    required this.icono,
    required this.titulo,
    required this.pasos,
    required this.textoBoton,
    required this.botonOscuro,
    required this.alPulsar,
  });

  final IconData icono;
  final String titulo;
  final List<String> pasos;
  final String textoBoton;
  final bool botonOscuro;
  final VoidCallback alPulsar;

  @override
  Widget build(BuildContext context) {
    final forma = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icono),
                const SizedBox(width: 10),
                Text(titulo, style: AppTema.titulo(tamano: 17)),
              ],
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < pasos.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 22,
                      child: Text('${i + 1}.', style: const TextStyle(fontWeight: FontWeight.w600)),
                    ),
                    Expanded(child: Text(pasos[i], style: const TextStyle(height: 1.4))),
                  ],
                ),
              ),
            const SizedBox(height: 6),
            if (botonOscuro)
              FilledButton(
                onPressed: alPulsar,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColores.texto,
                  minimumSize: const Size.fromHeight(48),
                  shape: forma,
                ),
                child: Text(textoBoton),
              )
            else
              OutlinedButton(
                onPressed: alPulsar,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColores.texto,
                  side: const BorderSide(color: AppColores.texto),
                  minimumSize: const Size.fromHeight(48),
                  shape: forma,
                ),
                child: Text(textoBoton),
              ),
          ],
        ),
      ),
    );
  }
}