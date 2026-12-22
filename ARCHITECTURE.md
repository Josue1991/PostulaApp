# Arquitectura de AI CV Tailor

La aplicación Flutter se está organizando con una arquitectura hexagonal (Ports & Adapters):

```text
UI (pages/widgets)
        |
Application (use cases)
        |
Ports (interfaces)
        |
Adapters (HTTP, persistencia, servicios externos)
        |
Backend API
```

## Primera vertical implementada

- `lib/domain/entities/profile.dart`: modelo de dominio independiente de Flutter y HTTP.
- `lib/application/ports/profile_repository.dart`: puerto que define cómo leer y guardar el perfil.
- `lib/application/use_cases/load_profile.dart`: caso de uso de lectura.
- `lib/application/use_cases/save_profile.dart`: caso de uso de guardado.
- `lib/infrastructure/http/http_profile_repository.dart`: adaptador HTTP concreto.
- `lib/core/config/app_config.dart`: configuración centralizada de la API.

La pantalla principal depende de los casos de uso, no de `http.Client` para las operaciones del perfil. Esto facilita sustituir el backend por un mock en pruebas o por otro adaptador sin cambiar la interfaz.

## Ejecución en Android

### Emulador Android

```bash
cd adaptacion_cv
flutter pub get
flutter run -d emulator-5554 --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

### Dispositivo físico

El dispositivo y el backend deben estar en la misma red. Sustituye `192.168.1.20` por la IP local del equipo donde corre FastAPI:

```bash
flutter run -d <device-id> --dart-define=API_BASE_URL=http://192.168.1.20:8000
```

El permiso de Internet y el tráfico HTTP local están habilitados en el manifest Android para desarrollo. En producción se recomienda usar HTTPS y retirar el tráfico cleartext.
