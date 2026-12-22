# AI CV Tailor / PostulaApp

Aplicación para registrar el perfil profesional, analizar vacantes, generar CV adaptados en español o inglés, crear cover letters y llevar el historial de postulaciones.

## Estructura del proyecto

```text
Postulaciones/
├── adaptacion_cv/       # Frontend Flutter Web y Android
├── backend/              # API FastAPI
├── docker-compose.yml    # Ejecución completa con Docker
├── ARCHITECTURE.md       # Arquitectura hexagonal del frontend
└── PROGRESO.md           # Estado de avance del proyecto
```

## Requisitos

- Python 3.11 o superior.
- Flutter 3.x y Dart 3.x.
- Docker Desktop, si se usará Docker.
- Android Studio y un emulador o dispositivo físico, si se ejecutará en Android.

## 1. Ejecutar el backend localmente

Desde la raíz del proyecto:

```powershell
cd backend
python -m venv .venv
\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

API y documentación:

- API: <http://localhost:8000>
- Swagger: <http://localhost:8000/docs>
- Health check: <http://localhost:8000/api/v1/health>

### Configuración opcional de Google Drive

Coloca las credenciales OAuth en:

```text
backend/secrets/google-oauth-client.json
```

La carpeta `backend/secrets/` no se versiona porque contiene información sensible.

### Proveedor local de IA opcional

El proyecto puede usar Ollama para generar resúmenes y traducciones. Si Ollama está instalado, configura sus variables según el entorno; si no está disponible, la aplicación usa un generador local de respaldo.

## 2. Ejecutar el frontend Flutter Web

En otra terminal:

```powershell
cd adaptacion_cv
flutter pub get
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000
```

Para compilar una versión web:

```powershell
flutter build web --release --dart-define=API_BASE_URL=http://localhost:8000
```

## 3. Ejecutar el frontend en Android

Verifica los dispositivos disponibles:

```powershell
cd adaptacion_cv
flutter devices
```

### Emulador Android

El emulador accede al backend del equipo mediante `10.0.2.2`:

```powershell
flutter pub get
flutter run -d <device-id> --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

### Dispositivo físico

Conecta el teléfono por USB o usa depuración inalámbrica. El teléfono y el equipo deben estar en la misma red. Reemplaza la IP por la IP local del equipo donde corre FastAPI:

```powershell
flutter run -d <device-id> --dart-define=API_BASE_URL=http://192.168.1.20:8000
```

Para generar un APK:

```powershell
flutter build apk --release --dart-define=API_BASE_URL=http://192.168.1.20:8000
```

Para desarrollo Android se habilitó el permiso de Internet y el tráfico HTTP local. En producción se recomienda usar HTTPS.

## 4. Ejecutar todo con Docker

Desde la raíz:

```powershell
docker compose up --build
```

Servicios disponibles:

- Frontend: <http://localhost:8080>
- Backend: <http://localhost:8000>
- Swagger: <http://localhost:8000/docs>

Para ejecutar en segundo plano:

```powershell
docker compose up --build -d
```

Para detener los servicios:

```powershell
docker compose down
```

Los datos SQLite se conservan en `backend/data/`. Los secretos se montan desde `backend/secrets/` y no se incluyen en la imagen ni en Git.

## 5. Ejecutar pruebas del backend

```powershell
cd backend
\.venv\Scripts\Activate.ps1
pytest -q
```

El conjunto actual contiene pruebas para salud, perfil, ofertas, extracción y adaptación del CV.

## Solución rápida de problemas

### El frontend no conecta con el backend

1. Comprueba que FastAPI esté activo en el puerto `8000`.
2. En Web usa `http://localhost:8000`.
3. En emulador Android usa `http://10.0.2.2:8000`.
4. En teléfono físico usa la IP local del equipo y verifica el firewall.

### Docker no inicia

Comprueba que Docker Desktop esté abierto y ejecuta:

```powershell
docker compose logs -f
```

### Flutter no detecta el dispositivo Android

Activa la depuración USB, acepta la autorización en el teléfono y vuelve a ejecutar:

```powershell
flutter devices
```

## Documentación adicional

- [Arquitectura hexagonal](./ARCHITECTURE.md)
- [Progreso del proyecto](./PROGRESO.md)
- [Plan inicial](./AI_CV_Tailor_Plan.md)
