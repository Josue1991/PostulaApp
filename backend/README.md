# AI CV Tailor - Backend

## Ejecutar localmente

```powershell
cd C:\Proyectos\Postulaciones\backend
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
.\.venv\Scripts\python.exe -m uvicorn app.main:app --reload --port 8000
```

Comprobación rápida: `http://localhost:8000/health`.

## Servicios opcionales

- **OCR:** instalar Tesseract y agregarlo al `PATH` de Windows.
- **IA local:** instalar Ollama y ejecutar `ollama pull llama3.2`.
- **Google Drive:** guardar `secrets/google-oauth-client.json` y configurar la URI de callback:
  `http://localhost:8000/api/v1/integrations/google-drive/callback`.

Las credenciales y tokens de `secrets/` están excluidos del repositorio.
