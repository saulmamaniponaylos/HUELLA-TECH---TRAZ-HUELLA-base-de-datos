# TrazHuella — Base de Datos (HuellaTech)

Repositorio del Trabajo Final (TF1) del curso **1ASI0787 – Base de Datos** (NRC `7964`), **Universidad Peruana de Ciencias Aplicadas (UPC)**.

- **Startup:** HuellaTech
- **Producto:** TrazHuella

## Integrantes

| Apellidos y Nombres | Código | Carrera |
| --- | --- | --- |
| Abendaño Huarancca, Loy Berry | U20251G949 | Ingeniería de Software |
| Alcántara Espinoza, Aldair Victor | U20251E893 | Ingeniería de Software |
| Arana Concepcion, Paulo Mattias | U202516112 | Ingeniería de Software |
| Cruz Lozano, Luis Angel | U20251F885 | Ingeniería de Software |
| Mamani Ponaylos, Saul | U20251G859 | Ingeniería de Software |
| Ticlla Quispe, Erick Jhampiere | U20251G853 | Ingeniería de Software |

## Estructura del repositorio

- `upc-pre-202610-1asi0787-7964-HuellaTech-report-tf1.docx` — Informe del Trabajo Final (TF1).
- `upc-pre-202610-1asi0787-7964-HuellaTech-keynote-tf1.pptx` — Presentación de sustentación (TF1).
- `upc-pre-202610-1asi0787-7964-HuellaTech-performance-tf1.docx` — Informe de participación del equipo.
- `upc-pre-202610-1asi0787-7964-HuellaTech-artifacts-tf1.zip` — Paquete comprimido de artefactos.
- `upc-pre-202610-1asi0787-7964-HuellaTech-artifacts-tf1/` — Artefactos del proyecto:
  - `SQL_Server/`: Diagrama entidad-relación físico (`.erd.json`), scripts DDL, scripts DML e inserts por integrante, vistas, triggers, transacciones, subconsultas, procedimientos almacenados, índices, funciones, reporte con cursor/plan de ejecución y respaldo `TrazHuella`.
  - `MongoDB/`: Modelo Hackolade (`.hck.json` y diagrama `.png`), validadores `$jsonSchema`, scripts de creación y carga (`01_crear_colecciones.js`, `02_cargar_datos.js`, `03_consultas.js`, `04_pruebas_validacion.js`), archivos `.json` y consultas `find()` / `aggregate()` por integrante.

## Control de versiones

El repositorio aplica **GitFlow** (`main`, `develop`, `feature/*`, `release/1.0.0`) y **Conventional Commits**.
