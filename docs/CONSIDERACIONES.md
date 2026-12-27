# Consideraciones para el sistema de inscripciones

Decisiones pendientes y supuestos de la estructura inicial. Marcar cada punto
cuando se decida.

## 1. Relación con `control`

- **Mismo proyecto Supabase**: `.env` usa la misma `SUPABASE_URL` y
  `SUPABASE_ANON_KEY` que `control`, y los mismos usuarios de Supabase Auth.
- **Mismos identificadores**: cursos `PKINDER … 6SECUN` (nombre de tabla) y
  códigos cortos `PK … 6S` (`ingresos_egresos.curso`), en
  `lib/servicios/cursos.dart`. Si cambian en `control`, cambiarlos aquí.
- Un alumno de `control` se identifica por **curso (tabla) + número de lista**.
  Las reinscripciones guardan ese par en `curso_anterior` / `numero_anterior`.
- El teléfono se guarda con el mismo JSON que `control`:
  `[{"responsable": "..."}, {"telefono": "..."}]`.
- Esta app **solo lee** las tablas de curso de `control`. Lo único que escribe
  es la tabla nueva `inscripciones`.

## 2. Decisiones pendientes

- [ ] **Paso a la nueva gestión.** Las tablas de curso de `control` no tienen
      columna de gestión: guardan solo el año actual. Al empezar la gestión
      nueva hay que decidir:
      a) archivar las tablas actuales (p. ej. `1BASICO_2026`) y llenar las
         tablas de curso con las inscripciones `Inscrito`, renumerando; o
      b) agregar una columna `gestion` a cada tabla de curso y filtrar por
         ella en `control` (exige cambios en todas sus pantallas y en las
         funciones RPC `estudiantes_fn`, `est_con_tran`, etc.).
      Recomendación: (a), con una función SQL `pasar_inscritos(gestion)` que
      se ejecute una vez, porque no obliga a tocar `control`.
- [ ] **Número de lista** en la nueva gestión: ¿orden alfabético por curso o
      por orden de inscripción?
- [ ] **Cobro de matrícula/inscripción**: ¿se registra en `ingresos_egresos`
      desde esta app? Si es así, usar el mismo formato que
      `control/lib/servicios/libro_contable.dart` (`clave`, `recibo`,
      `concepto`, `curso` con código corto, etc.) y decidir quién numera los
      recibos para que no choquen con `control`.
- [ ] **Cuotas por curso** para la nueva gestión: ¿tabla de tarifas
      (`cuotas_gestion`) o se escribe a mano en cada inscripción?
- [ ] **Datos obligatorios**: C.I., fecha de nacimiento, RUDE, documentos
      entregados (certificado de nacimiento, libreta), foto (bucket
      `fotos-alumnos` de `control`, ruta `{codigo}/{numero}.jpg`, que solo
      existe después de tener número de lista).
- [ ] **Cupos por curso**: ¿límite de alumnos por curso?
- [ ] **Permisos**: hoy cualquier usuario autenticado lee/crea/edita. ¿Solo
      `admin` (`app_metadata.role`) puede anular o cambiar cuotas?
- [ ] **Alumnos con deuda** en la gestión actual: ¿se bloquea o se avisa al
      reinscribir? (los datos de pagos están en `ingresos_egresos`).
- [ ] **Hermanos / descuentos / becas**: el estado `Becado` existe en
      `control`; definir si se arrastra.
- [ ] **Plataforma**: Windows (MSIX, como `control`) y/o web para que los
      padres hagan una preinscripción.

## 3. Puesta en marcha

1. Revisar y ejecutar `supabase/migrations/001_inscripciones.sql` en
   Supabase → SQL Editor (crea solo la tabla `inscripciones` con RLS).
2. `.env` ya contiene las credenciales de `control` (no se sube a git).
   Opcional: `GESTION_INSCRIPCION=2027` para fijar la gestión; si no, se
   calcula (de julio en adelante se inscribe para el año siguiente).
3. `flutter pub get` y `flutter run -d windows`.
