# Progreso de AI CV Tailor

**Última actualización:** 21 de diciembre de 2026
**Avance estimado del MVP:** **97%**

> El porcentaje representa el avance de las funcionalidades del MVP descritas
> en [AI_CV_Tailor_Plan.md](./AI_CV_Tailor_Plan.md), no el número de archivos
> ni las líneas de código.

## Tareas realizadas

### Entorno y arquitectura

- [x] Crear el proyecto Flutter inicial en `adaptacion_cv/`.
- [x] Inicializar el repositorio Git en la raíz.
- [x] Configurar el wrapper de Gradle con Gradle 8.13.
- [x] Crear el backend FastAPI en `backend/`.
- [x] Configurar un entorno Python aislado.
- [x] Añadir configuración CORS para Flutter Web.
- [x] Persistir perfiles y ofertas en SQLite.
- [x] Centralizar la URL de API para Web, emulador Android y dispositivo físico mediante `--dart-define`.
- [x] Crear la primera vertical hexagonal del perfil: dominio, puerto, casos de uso y adaptador HTTP.
- [x] Habilitar permiso de Internet y comunicación HTTP local para Android en desarrollo.
- [x] Documentar la arquitectura y ejecución Android en `ARCHITECTURE.md`.

### Comunicación Flutter ↔ FastAPI

- [x] Crear endpoint `GET /health`.
- [x] Crear endpoint versionado `GET /api/v1/health`.
- [x] Implementar consulta de salud desde Flutter.

### Perfil profesional

- [x] Definir modelos Pydantic para perfil, experiencia y educación.
- [x] Añadir certificaciones y habilidades.
- [x] Modelar tecnologías con nivel, años de experiencia y evidencia.
- [x] Mantener compatibilidad con habilidades antiguas en formato de texto.
- [x] Crear `GET /api/v1/profile`.
- [x] Crear `PUT /api/v1/profile`.
- [x] Crear formulario Flutter para datos personales.
- [x] Crear formularios dinámicos de experiencia y educación.

### Ofertas laborales

- [x] Definir el modelo de oferta laboral.
- [x] Crear `POST /api/v1/jobs`.
- [x] Crear `GET /api/v1/jobs`.
- [x] Crear formulario Flutter para registrar una oferta.
- [x] Crear pantalla Flutter para listar ofertas guardadas.
- [x] Cargar documentos PDF y DOCX desde Flutter Web.

### Análisis inicial

- [x] Extraer tecnologías y palabras clave con reglas determinísticas.
- [x] Identificar responsabilidades y requisitos marcados en el texto.
- [x] Crear `POST /api/v1/analysis/job`.
- [x] Crear `POST /api/v1/analysis/match`.
- [x] Mostrar coincidencias, brechas y porcentaje estimado en Flutter.
- [x] Generar una propuesta de CV adaptado a partir del perfil y la oferta.
- [x] Priorizar habilidades y experiencias existentes sin inventar información.
- [x] Mostrar la propuesta desde Flutter con advertencias de revisión humana.
- [x] Crear editor Flutter para revisar titular, resumen, habilidades y experiencia.
- [x] Generar y llenar automáticamente el resumen profesional desde el formulario.
- [x] Seleccionar idioma del documento adaptado (español o inglés) y advertir sobre traducción pendiente.
- [x] Validar campos obligatorios y exigir nivel en tecnologías y habilidades.
- [x] Crear modelo y persistencia SQLite para el historial de postulaciones.
- [x] Registrar estado, idioma, fecha y documentos asociados a cada postulación.
- [x] Crear pantalla Flutter para listar y filtrar el historial de postulaciones.
- [x] Exportar el historial en CSV compatible con Excel desde Flutter Web.
- [x] Preparar exportación nativa `.xlsx` del historial de postulaciones.
- [x] Crear formulario Flutter para registrar nuevas postulaciones.
- [x] Extraer empresa, cargo y descripción desde el enlace de una vacante.
- [x] Generar el CV adaptado desde cada registro del historial de postulaciones.
- [x] Guardar el CV adaptado aprobado dentro de la postulación.
- [x] Exportar el CV aprobado de una postulación a PDF.
- [x] Exportar el CV aprobado de una postulación a DOCX.
- [x] Configurar autorización OAuth para Google Drive.
- [x] Subir PDF y DOCX aprobados a la carpeta `AI CV Tailor` de Google Drive.
- [x] Añadir aprobación explícita del borrador antes de exportar.
- [x] Añadir pruebas unitarias iniciales para salud, perfil, ofertas y matching.

### Procesamiento de documentos

- [x] Crear endpoint para extraer texto de PDF y DOCX.
- [x] Extraer texto de PDF con PyMuPDF.
- [x] Extraer texto de DOCX con python-docx.
- [x] Validar extensión y limitar archivos a 10 MB.
- [x] Mostrar el texto extraído en Flutter.
- [x] Generar un borrador de perfil desde el texto extraído.
- [x] Devolver el borrador al formulario Flutter para revisión humana.
- [x] Extraer certificaciones desde secciones con listas.
- [x] Añadir extracción OCR para imágenes de vacantes.
- [x] Autocompletar empresa, cargo y descripción desde una imagen.
- [x] Generar y guardar una cover letter en español o inglés por postulación.
- [x] Actualizar el estado de cada postulación desde el historial.
- [x] Guardar y consultar múltiples versiones del CV generado por postulación.
- [x] Comparar el CV adaptado con el perfil maestro desde el editor.
- [x] Recuperar versiones anteriores y cargarlas nuevamente en el editor.
- [x] Documentar la ejecución local y los servicios opcionales.
- [x] Ejecutar y estabilizar las pruebas automatizadas iniciales: 10 pruebas aprobadas.
- [x] Añadir proveedor local opcional con Ollama para generar el resumen profesional.
- [x] Traducir el CV adaptado completo al inglés con salida estructurada.

## Tareas pendientes

### Siguiente sesión

- [ ] Probar el flujo completo con el CV real y revisar casos de formato.
- [x] Implementar OCR para imágenes.
- [ ] Completar persistencia del editor avanzado y aprobación del borrador.
- [ ] Preparar exportación a PDF y DOCX.

### Prioridad inmediata

- [x] Persistir perfiles y ofertas en SQLite.
- [ ] Separar la interfaz Flutter en widgets y servicios.
- [ ] Añadir manejo centralizado de errores y estados de red.
- [ ] Ejecutar y estabilizar todas las pruebas automatizadas.

### Procesamiento de documentos pendiente

- [x] Cargar imágenes de ofertas.
- [x] Añadir OCR con Tesseract.
- [ ] Mejorar la extracción de experiencias y educación desde documentos.

### IA y adaptación

- [ ] Crear abstracción de proveedores de IA.
- [ ] Integrar Ollama como proveedor local.
- [ ] Diseñar prompts con salidas estructuradas.
- [ ] Generar una propuesta de CV adaptado.
- [ ] Validar evidencias para evitar información inventada.

### Editor y exportación

- [x] Crear editor de CV adaptado.
- [x] Editar titular, resumen, habilidades, experiencia, educación y certificaciones.
- [ ] Comparar CV maestro y CV adaptado.
- [ ] Aprobar o descartar sugerencias.
- [ ] Exportar a PDF.
- [ ] Exportar a DOCX.

### Historial y calidad

- [ ] Guardar versiones de CV y análisis.
- [ ] Relacionar oferta, perfil y versión generada.
- [ ] Añadir pruebas de integración.
- [ ] Documentar ejecución local completa.
- [ ] Preparar Docker y despliegue.

## Criterio del porcentaje

El 97% refleja que ya existe una base funcional para:

1. Registrar un perfil profesional.
2. Registrar ofertas laborales en texto.
3. Analizar palabras clave de una oferta.
4. Comparar una oferta con el perfil.
5. Persistir datos básicos en SQLite.
6. Cargar y extraer texto de CV en PDF/DOCX.
7. Visualizar los resultados en Flutter Web.

Todavía faltan OCR, extracción avanzada, IA generativa, persistencia del editor, exportación,
historial completo y pruebas de integración.
