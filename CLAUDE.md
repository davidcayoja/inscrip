# CLAUDE.md

## Overview

"inscrip" is a Flutter app (Windows first) for receiving enrollments
(inscripciones) for the next school year ("gestión") of the JOHN ANDREWS
school. It shares the Supabase project, Auth users, and identifiers of the
sibling app `../control` (school finance). UI text, identifiers, and
table/column names are in Spanish; keep new code consistent with that.

## Commands

```powershell
flutter pub get
flutter run -d windows
flutter analyze
flutter test
```

## Configuration

`.env` (template `.env.example`, git-ignored, bundled as an asset) holds
`SUPABASE_URL` / `SUPABASE_ANON_KEY` — the same values as `control/.env` —
and optionally `GESTION_INSCRIPCION`.

The institution name and enrollment year come from the Supabase table
`configura` (`nombre_inst`, `gestion_inscrip`), read once by the menu
(`Inicio`) and passed to every screen. `GESTION_INSCRIPCION`, then
`gestionPorFecha` (next year from July on), are only fallbacks, and are what
the login shows because `configura` returns no rows before signing in.

## Architecture

- `lib/main.dart` → `auth/login_page.dart` → `pantallas/inicio.dart` (menu).
- `pantallas/`: `form_inscripcion.dart` (new student, or re-enrollment when
  given an `AlumnoControl`), `reinscripcion.dart` (pick a current student
  from a control course table), `lista_inscripciones.dart`.
- `servicios/inscripciones_repositorio.dart` is the only place that calls
  Supabase. Screens must go through it (unlike `control`, where screens
  query directly).
- `servicios/cursos.dart` mirrors `control/lib/servicios/cursos.dart`
  (course table names `PKINDER…6SECUN`, short codes `PK…6S`) plus
  `siguienteCurso`. Keep both in sync.
- `servicios/responsable_json.dart`: the `telefono` JSON format used by
  control's course tables.
- `modelos/inscripcion.dart`: row model of `inscripciones`.

## Data rules

- Only table this app writes: `inscripciones`
  (`supabase/migrations/*.sql`, applied manually and in order).
- control's course tables and `ingresos_egresos` are read-only from here
  until the open decisions in `docs/CONSIDERACIONES.md` are settled.
- `conductores` (destinations and drivers, maintained by `../admin`) and
  `configura` are read-only too.
- A control student is identified by course table + `numero`.
