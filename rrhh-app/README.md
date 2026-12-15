# rrhh-app

App Flutter del módulo RRHH (Grupo 5). Android + web.

## Estructura

```
lib/
├── config.dart        URL de la API por defecto (API_BASE_URL)
├── models/            Clases que copian el contrato (docs/openapi.yaml)
├── services/          Clientes HTTP (uno por recurso)
├── providers/         Estado de las pantallas (provider)
├── screens/           Pantallas (una carpeta por paquete)
└── widgets/           Piezas reutilizables
```

Cada paquete añade su pestaña en `screens/home_screen.dart`.

## Ejecutar

Con `rrhh-service` arrancado en el puerto 8085:

```
flutter pub get
flutter run -d chrome --web-port 8095
```

El puerto 8095 es el que permite el CORS del backend.

En la web se puede abrir una pestaña directamente: `?pestana=1` (Solicitar), `?pestana=2` (Bandeja) o `?ajustes=1`.

En el emulador de Android la API es `http://10.0.2.2:8085/api` (se cambia en **Ajustes**, el icono ⚙️).

## Tests

```
flutter test
```
