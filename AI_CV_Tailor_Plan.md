# AI CV Tailor --- Descripción y plan de desarrollo

**Tipo:** Aplicación multiplataforma asistida por inteligencia
artificial\
**Objetivo:** Adaptar un currículum vitae (CV) maestro a distintas
ofertas laborales, manteniendo la veracidad de la experiencia del
candidato y permitiendo revisar y descargar cada versión generada.

## 1. Descripción general

AI CV Tailor permitirá que una persona cargue su CV inicial y seleccione
una oferta laboral mediante texto, PDF o imagen. La aplicación analizará
los requisitos del puesto, los comparará con el perfil profesional y
propondrá una versión del CV enfocada en esa vacante.

El usuario podrá revisar, editar y aprobar los cambios antes de exportar
el documento en PDF o DOCX.

### Problema que resuelve

Los candidatos suelen utilizar el mismo CV para diferentes vacantes.
Adaptarlo manualmente consume tiempo y puede hacer que experiencias o
habilidades relevantes no destaquen lo suficiente.

### Propuesta de valor

-   Personalizar el CV para cada oferta laboral.
-   Identificar coincidencias y brechas entre el perfil y la vacante.
-   Destacar experiencia y habilidades relevantes.
-   Mejorar la redacción y organización del contenido.
-   Generar documentos PDF y DOCX.
-   Mantener la veracidad de la información profesional.

**Regla fundamental:** la IA no debe inventar experiencia, tecnologías,
certificaciones, estudios ni logros. Solo puede reorganizar, resumir y
mejorar la presentación de información respaldada por el CV maestro o
confirmada por el usuario.

## 2. Objetivos del producto

### Objetivo general

Desarrollar una aplicación multiplataforma que utilice modelos de
lenguaje para analizar ofertas laborales y generar currículums
personalizados a partir de un perfil profesional registrado.

### Objetivos específicos

1.  Centralizar la información profesional en un CV maestro.
2.  Procesar ofertas laborales en texto, PDF e imágenes.
3.  Extraer requisitos técnicos, experiencia y competencias.
4.  Comparar los requisitos con la trayectoria del candidato.
5.  Generar contenido adaptado a cada puesto.
6.  Permitir la revisión y edición manual.
7.  Exportar documentos profesionales en PDF y DOCX.
8.  Mantener un historial de ofertas y versiones generadas.

## 3. Alcance funcional: módulos

### Módulo 1. Gestión del perfil profesional

-   Crear y mantener el perfil del candidato.
-   Cargar un CV inicial.
-   Registrar experiencia, educación, habilidades y certificaciones.
-   Mantener un CV maestro editable.

### Módulo 2. Gestión de ofertas laborales

-   Pegar la descripción de una vacante.
-   Subir archivos PDF o imágenes.
-   Extraer texto de imágenes mediante OCR.
-   Guardar ofertas y datos de las empresas.

### Módulo 3. Análisis de ofertas

-   Identificar tecnologías y herramientas.
-   Extraer experiencia requerida.
-   Identificar responsabilidades.
-   Clasificar requisitos obligatorios y deseables.

### Módulo 4. Evaluación de compatibilidad

-   Comparar el CV con la oferta.
-   Identificar coincidencias.
-   Detectar brechas profesionales.
-   Calcular un índice de compatibilidad explicable.

El porcentaje será una estimación basada en criterios transparentes, no
una puntuación oficial de un sistema ATS.

### Módulo 5. Adaptación mediante IA

-   Mejorar el resumen profesional.
-   Priorizar experiencia relevante.
-   Adaptar la descripción de responsabilidades.
-   Destacar palabras clave respaldadas por el perfil.
-   Proponer mejoras sin inventar información.

### Módulo 6. Editor de CV

-   Visualizar el resultado.
-   Modificar secciones.
-   Comparar la versión original y la adaptada.
-   Aprobar o descartar sugerencias.

### Módulo 7. Generación de documentos

-   Utilizar plantillas profesionales.
-   Exportar a PDF.
-   Exportar a DOCX.
-   Mantener un formato claro y compatible con sistemas ATS.

### Módulo 8. Historial de postulaciones

-   Guardar vacantes analizadas.
-   Registrar los CV generados.
-   Identificar empresa y puesto.
-   Hacer seguimiento del estado de cada postulación.

## 4. Arquitectura y stack tecnológico

La arquitectura será modular y desacoplada. Flutter gestionará la
experiencia del usuario y Python centralizará la lógica de negocio y los
servicios de IA.

  -----------------------------------------------------------------------
  Componente              Tecnología              Responsabilidad
  ----------------------- ----------------------- -----------------------
  Frontend                Flutter / Dart          Interfaz
                                                  multiplataforma

  Backend                 Python / FastAPI        API REST y lógica de
                                                  negocio

  Validación              Pydantic                Esquemas y validación
                                                  de datos

  IA local                Ollama                  Ejecución local de
                                                  modelos LLM

  IA externa              Proveedores con cuota   Acceso opcional a
                          gratuita                modelos externos

  Procesamiento PDF       PyMuPDF                 Extracción de texto

  Procesamiento DOCX      python-docx             Lectura y generación de
                                                  Word

  OCR                     Tesseract               Extracción de texto
                                                  desde imágenes

  Base de datos inicial   SQLite                  Datos e historial

  Base de datos futura    PostgreSQL              Persistencia para
                                                  despliegue

  Testing                 Pytest                  Pruebas automatizadas
                                                  del backend

  Control de versiones    Git / GitHub            Código fuente y
                                                  colaboración

  Contenedores            Docker                  Entornos reproducibles
  -----------------------------------------------------------------------

### 4.1. Arquitectura de alto nivel

``` text
Flutter (Dart)
      |
      | HTTP / REST / JSON
      v
Python + FastAPI
      |
      +-- API y lógica de negocio
      |
      +-- Procesamiento de documentos
      |      +-- PDF
      |      +-- DOCX
      |      +-- OCR / imágenes
      |
      +-- Servicios de IA
      |      +-- Ollama (local)
      |      +-- Proveedores externos
      |
      +-- Persistencia
             +-- SQLite (inicial)
             +-- PostgreSQL (futuro)
```

Flutter no se comunicará directamente con Ollama ni con proveedores
externos. Todas las solicitudes pasarán por FastAPI para centralizar
seguridad, validaciones, selección de modelos y control de proveedores.

### 4.2. Organización propuesta del backend

``` text
backend/
├── app/
│   ├── main.py
│   ├── api/
│   │   └── routes/
│   │       ├── profile.py
│   │       ├── resumes.py
│   │       ├── jobs.py
│   │       ├── analysis.py
│   │       └── applications.py
│   ├── core/
│   │   ├── config.py
│   │   └── security.py
│   ├── models/
│   ├── schemas/
│   ├── repositories/
│   ├── services/
│   │   ├── resume_service.py
│   │   ├── job_service.py
│   │   └── matching_service.py
│   ├── ai/
│   │   ├── providers/
│   │   │   ├── ollama.py
│   │   │   └── cloud.py
│   │   ├── prompts/
│   │   └── ai_service.py
│   ├── document_processing/
│   │   ├── pdf_processor.py
│   │   ├── docx_processor.py
│   │   └── image_processor.py
│   └── document_generation/
│       ├── pdf_generator.py
│       └── docx_generator.py
└── tests/
```

La estructura es una propuesta inicial. Se implementará gradualmente y
se ajustará cuando las necesidades reales del producto estén más claras.

### 4.3. Integración de modelos de IA

Se utilizará una abstracción de proveedores, inspirada en el patrón
**Strategy**, para intercambiar modelos sin modificar la lógica
principal del negocio.

-   **Ollama:** procesamiento local, experimentación y mayor control
    sobre los documentos.
-   **Proveedor externo:** opción para tareas que requieran un modelo
    más potente.
-   **Fallback:** posibilidad de seleccionar otro proveedor cuando el
    principal no esté disponible.

Los servicios externos pueden tener límites, requisitos de registro y
cambios en sus planes gratuitos. La aplicación deberá seguir funcionando
con Ollama cuando no haya conexión a Internet.

Las claves API se almacenarán únicamente en el backend, nunca en la
aplicación Flutter. Antes de enviar datos personales a un proveedor
externo, se deberá informar al usuario y permitirle decidir.

## 5. Flujo de inteligencia artificial

``` text
CV maestro + oferta laboral
          |
          v
1. Ingesta de documentos
          |
          v
2. Extracción de texto
   PDF / DOCX / OCR
          |
          v
3. Estructuración de datos
   Esquemas Pydantic
          |
          v
4. Análisis de la oferta y del perfil
          |
          v
5. Comparación de requisitos
          |
          v
6. Generación de propuesta de CV
          |
          v
7. Validación de evidencias y revisión humana
          |
          v
8. Exportación PDF / DOCX
```

No se utilizará un LLM para todas las tareas. Se combinarán:

-   Reglas determinísticas para validar datos.
-   Extracción de texto para procesar documentos.
-   Similitud semántica para comparar conceptos.
-   Modelos LLM para analizar y redactar.
-   Validaciones posteriores para reducir alucinaciones.

Cada afirmación añadida o reformulada en el CV deberá poder relacionarse
con información del CV maestro o con una confirmación explícita del
usuario.

## 6. Modelo de datos inicial

  Entidad               Información
  --------------------- ------------------------
  User                  Datos del usuario
  ProfessionalProfile   Perfil profesional
  Resume                CV maestro y versiones
  Experience            Experiencia laboral
  Education             Formación académica
  Skill                 Habilidades
  JobOffer              Oferta de empleo
  JobRequirement        Requisitos extraídos
  ResumeAnalysis        Resultado del análisis
  TailoredResume        CV adaptado
  Application           Postulación

### Relaciones principales

-   Un usuario tiene un perfil profesional.
-   Un perfil puede tener varios CV.
-   Un usuario puede guardar múltiples ofertas.
-   Una oferta puede tener múltiples requisitos.
-   Una oferta puede generar varios análisis y versiones de CV.
-   Cada postulación puede relacionarse con una versión específica del
    CV.

Se conservará la relación entre el CV maestro, la oferta y cada versión
generada para permitir trazabilidad y recuperación de versiones
anteriores.

## 7. Requisitos no funcionales

-   **Privacidad:** procesamiento local por defecto y consentimiento
    antes de utilizar proveedores externos.
-   **Seguridad:** validación de archivos, límites de tamaño y
    protección de datos.
-   **Mantenibilidad:** separación por módulos y responsabilidades.
-   **Escalabilidad:** posibilidad de migrar de SQLite a PostgreSQL.
-   **Disponibilidad:** funcionamiento local sin depender de APIs
    externas.
-   **Usabilidad:** interfaz adaptable a diferentes tamaños de pantalla.
-   **Trazabilidad:** conservar las modificaciones realizadas por la IA.
-   **Calidad:** pruebas unitarias y de integración.

La aplicación no prometerá que un CV superará todos los filtros ATS.
Buscará generar documentos claros, estructurados y alineados con la
vacante.

## 8. Roadmap de desarrollo

El desarrollo se organizará en seis fases.

  Fase   Desarrollo                   Resultado esperado
  ------ ---------------------------- ------------------------------
  1      Entorno y arquitectura       Proyecto inicial configurado
  2      Gestión de CV y documentos   CV maestro procesado
  3      Análisis de ofertas          Requisitos estructurados
  4      Integración de IA            Comparación y adaptación
  5      Editor y exportación         CV descargable
  6      Historial y despliegue       MVP completo

### Estimación de planificación

Con una disponibilidad aproximada de tres horas semanales:

  Semanas   Objetivo
  --------- ----------------------------------------
  1--2      Preparación del entorno y arquitectura
  3--4      Gestión y procesamiento de documentos
  5--6      Análisis de ofertas
  7--9      Integración de IA
  10--11    Adaptación y generación de CV
  12--13    Editor y experiencia de usuario
  14--16    Pruebas, documentación y despliegue

Es una estimación inicial, no una fecha garantizada. Las fases podrán
extenderse según el aprendizaje, las pruebas y el rendimiento del
hardware.

## 9. Criterios de aceptación del MVP

La primera versión se considerará funcional cuando permita:

-   [ ] Cargar un CV en PDF o DOCX.
-   [ ] Extraer y visualizar la información del CV.
-   [ ] Introducir una oferta laboral en texto.
-   [ ] Cargar una imagen de una oferta.
-   [ ] Extraer los requisitos de la oferta.
-   [ ] Comparar los requisitos con el perfil profesional.
-   [ ] Mostrar coincidencias y brechas.
-   [ ] Generar una versión personalizada del CV.
-   [ ] Editar el resultado antes de aprobarlo.
-   [ ] Descargar el resultado en PDF y DOCX.
-   [ ] Guardar el historial de versiones.

## 10. Evolución futura

Una vez validado el MVP, se podrán evaluar las siguientes
funcionalidades:

-   Plantillas profesionales personalizables.
-   Soporte para múltiples idiomas.
-   Generación de cartas de presentación.
-   Preparación de entrevistas a partir de cada oferta.
-   Análisis de salarios y competencias demandadas.
-   Seguimiento de postulaciones.
-   Integraciones autorizadas con plataformas de empleo.
-   Despliegue en la nube y soporte multiusuario.

Estas funcionalidades no forman parte del alcance inicial del MVP.

## 11. Objetivos de aprendizaje AI Engineer

El proyecto también funcionará como una ruta práctica de aprendizaje.

  Área                 Conceptos
  -------------------- ---------------------------------------
  Python               POO, tipado, asincronía y APIs
  Backend              REST, arquitectura y validaciones
  LLM                  Tokens, contexto e inferencia
  Prompt Engineering   Instrucciones y salidas estructuradas
  NLP                  Extracción y análisis semántico
  Embeddings           Representaciones vectoriales
  RAG                  Recuperación de información
  AI Engineering       Evaluación, proveedores y guardrails
  DevOps               Git, Docker y despliegue

No se incorporarán RAG ni bases vectoriales únicamente por utilizar
tecnologías de moda. Primero se comprobará si aportan valor al problema.

## 12. Principios de desarrollo

1.  Priorizar herramientas gratuitas y open source.
2.  Construir funcionalidades pequeñas y comprobables.
3.  Documentar las decisiones arquitectónicas.
4.  Escribir pruebas desde las primeras funcionalidades.
5.  Evitar dependencias innecesarias.
6.  Mantener el control humano sobre el CV generado.
7.  Proteger la información personal del candidato.
8.  Mantener el sistema independiente del proveedor de IA.

## 13. Criterio de éxito

AI CV Tailor será exitoso si reduce significativamente el tiempo
necesario para adaptar un CV a una oferta, mantiene la fidelidad de la
trayectoria profesional y produce un documento que el candidato pueda
revisar y utilizar para postularse.

El primer usuario de validación será el propio desarrollador, utilizando
ofertas reales de puestos .NET, Full Stack y AI Engineer.

------------------------------------------------------------------------

## Próximo paso

Convertir este documento en tareas técnicas del Sprint 1:

1.  Configurar el repositorio Git.
2.  Crear el proyecto Flutter.
3.  Crear el backend FastAPI.
4.  Definir la primera comunicación entre Flutter y FastAPI.
5.  Documentar cómo ejecutar ambos componentes localmente.
