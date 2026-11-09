import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app/router.dart';
import 'app/theme.dart';
import 'data/local/almacen_local.dart';

Future<void> main() async {
  // Necesario antes de hacer cosas asíncronas al arrancar.
  WidgetsFlutterBinding.ensureInitialized();

  // Nombres de meses y días en español e inglés ("9 nov 2026").
  await initializeDateFormatting('es');
  await initializeDateFormatting('en');

  // Abrimos la base de datos local antes de mostrar la app.
  await AlmacenLocal.iniciar();

  // ProviderScope es lo que permite usar Riverpod en toda la app.
  runApp(const ProviderScope(child: GastitoApp()));
}

class GastitoApp extends StatelessWidget {
  const GastitoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Gastito',
      debugShowCheckedModeBanner: false,
      theme: AppTema.claro(),
      routerConfig: router,
      // Idiomas: de momento fijamos el español. El inglés llegará más adelante.
      locale: const Locale('es'),
      supportedLocales: const [Locale('es'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
