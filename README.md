# Gastito

Sabe en qué se te va el dinero.

Gastito es una app de gestión de gastos personales para iPhone, Android y web. Su idea principal es que los pagos con el móvil se apunten solos, para ver de un vistazo cuánto gastas cada mes y en qué.

> **Estado:** en desarrollo. Todas las pantallas funcionan con los datos guardados en el dispositivo; la conexión con Firebase es el siguiente paso.

## Funciones

- **Resumen del mes**: total gastado frente al presupuesto, lo que te queda y los días que faltan.
- **Apuntar gastos**: importe, comercio, fecha, nota, categoría y método de pago. Se pueden editar y borrar.
- **Categoría automática por comercio**: escribe «Mercadona» y se marca Comida; «Repsol», Transporte.
- **Movimientos**: lista agrupada por día, con buscador, filtros y navegación por meses.
- **Estadísticas**: gráfico de barras por semana, mes o año, con totales, medias y reparto por categoría.
- **Presupuesto**: límite mensual y por categoría, con barras que cambian de color al acercarte al límite.
- **Categorías personalizables**: 7 de serie y las tuyas, con nombre, color e icono.
- **Acceso**: crear cuenta e iniciar sesión *(provisional, en local)*.
- **Registro automático** *(próximamente)*:
  - iPhone: automatización «Transacción» de Atajos con Apple Pay.
  - Android: macro de MacroDroid que lee la notificación de Google Wallet.
- **Idiomas**: español *(inglés próximamente)*. Moneda: euro.

## Tecnología

| Parte | Herramienta |
|---|---|
| App | [Flutter](https://flutter.dev) (Dart) |
| Navegación | `go_router` |
| Estado | `flutter_riverpod` |
| Datos en local | `hive_ce` |
| Gráficos | `fl_chart` |
| Idiomas y formato | `intl` |
| Nube *(próximamente)* | [Firebase](https://firebase.google.com): Authentication, Firestore y Hosting |

La app se publica primero como **web app (PWA)**, que se instala desde el navegador en cualquier móvil. Las versiones para App Store y Google Play salen del mismo código.

## Arquitectura

El código está separado en capas para que las pantallas no dependan de dónde se guardan los datos:

```
lib/
├── main.dart          → arranque de la app
├── app/               → tema, rutas y formato de importes
├── models/            → Gasto, Categoria, Presupuesto
├── data/
│   ├── repositorios.dart   → contratos: qué se puede hacer con los datos
│   ├── local/              → implementación con Hive
│   └── providers.dart      → une los datos con las pantallas (Riverpod)
├── features/          → una carpeta por pantalla
└── widgets/           → piezas reutilizables
```

Las pantallas solo conocen los **contratos** de `repositorios.dart`. Hoy los cumple la versión local con Hive; para pasar a Firestore basta con crear otra implementación y cambiarla en `providers.dart`, sin tocar ninguna pantalla.

Los importes se guardan en **céntimos** (enteros) para evitar los errores de redondeo de los decimales.

## Cómo arrancarla

Necesitas [Flutter](https://docs.flutter.dev/get-started/install) instalado.

```bash
git clone https://github.com/RusoPruebas/Gastito.git
cd Gastito
flutter pub get
flutter run -d chrome
```

### Desde WSL

Desde WSL, Chrome no se abre directamente. Arranca un servidor y abre la dirección en el navegador de Windows:

```bash
flutter run -d web-server --web-port 8080
```

Después entra en `http://localhost:8080`. Pulsa `r` en la terminal para recargar los cambios. Si la página se queda en blanco, prueba con `--release`.

## Hoja de ruta

- [x] Diseño de las pantallas
- [x] Proyecto, estructura y paquetes
- [x] Tema visual y navegación
- [x] Modelos de datos y almacenamiento local
- [x] Añadir, editar y borrar gastos
- [x] Movimientos con buscador y filtros
- [x] Inicio con presupuesto y gráfico por categorías
- [x] Presupuesto mensual y por categoría
- [x] Estadísticas por semana, mes y año
- [x] Categorías personalizables
- [x] Pantallas de acceso y registro automático *(provisionales)*
- [ ] Firebase: cuentas reales, datos en la nube y sincronización
- [ ] Publicación en Firebase Hosting
- [ ] Registro automático con Atajos y MacroDroid
- [ ] Avisos de presupuesto, inglés y versión instalable (PWA)
- [ ] Publicación en App Store y Google Play

## Privacidad

Los datos de gastos son de cada usuario. Gastito no vende ni comparte datos con terceros.