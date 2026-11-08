# Gastito

Sabe en qué se te va el dinero.

Gastito es una app de gestión de gastos personales para iPhone, Android y web. Su idea principal es que los pagos con el móvil se apunten solos, para ver de un vistazo cuánto gastas cada mes y en qué.

> **Estado:** en desarrollo. De momento los datos se guardan en local; la conexión con la nube llegará más adelante.

## Funciones

- **Resumen del mes**: total gastado frente al presupuesto y lo que te queda.
- **Gastos por categorías**: comida, casa, transporte, ocio… con gráficos.
- **Categorías personalizables**: vienen unas por defecto y puedes crear las tuyas.
- **Presupuesto y avisos**: límite mensual y por categoría, con aviso al llegar al 80 % y al pasarte.
- **Estadísticas**: evolución mes a mes y reparto por categoría.
- **Registro automático** *(próximamente)*:
  - iPhone: automatización «Transacción» de Atajos con Apple Pay.
  - Android: macro de MacroDroid que lee la notificación de Google Wallet.
- **Idiomas**: español e inglés. Moneda: euro.

## Tecnología

| Parte | Herramienta |
|---|---|
| App | [Flutter](https://flutter.dev) (Dart) |
| Navegación | `go_router` |
| Estado | `riverpod` |
| Datos en local | `hive` |
| Gráficos | `fl_chart` |
| Idiomas y formato | `intl` |
| Nube *(más adelante)* | [Supabase](https://supabase.com) |

La app se publica primero como **web app (PWA)**, que se instala desde el navegador en cualquier móvil. Las versiones para App Store y Google Play salen del mismo código.

## Cómo arrancarla

Necesitas [Flutter](https://docs.flutter.dev/get-started/install) instalado.

```bash
git clone https://github.com/RusoPruebas/gastito.git
cd gastito
flutter pub get
flutter run -d chrome
```

### Desde WSL

Desde WSL, Chrome no se abre directamente. Arranca un servidor y abre la dirección en el navegador de Windows:

```bash
flutter run -d web-server --web-port 8080
```

Después entra en `http://localhost:8080`. Si la página se queda en blanco en modo depuración, prueba con `--release`.

## Hoja de ruta

- [x] Diseño de las pantallas
- [x] Proyecto Flutter creado
- [ ] Estructura del proyecto y paquetes
- [ ] Tema visual (colores, tipografías, navegación)
- [ ] Modelos de datos y almacenamiento local
- [ ] Pantallas: añadir gasto, movimientos, inicio, categorías, presupuesto, estadísticas
- [ ] Avisos de presupuesto e idiomas
- [ ] Versión web instalable (PWA)
- [ ] Conexión con Supabase: cuentas, sincronización y registro automático
- [ ] Publicación en App Store y Google Play

## Privacidad

Los datos de gastos son de cada usuario. Gastito no vende ni comparte datos con terceros.