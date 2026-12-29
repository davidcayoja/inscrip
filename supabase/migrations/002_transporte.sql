-- =====================================================================
-- Datos de transporte escolar en las inscripciones (no hay tabla aparte).
--
-- En la base actual estas columnas YA se agregaron a mano: no hace falta
-- ejecutarlo. Queda para poder recrear la base; se puede repetir sin riesgo.
--
-- Mismos nombres que las tablas de curso (ver admin, "Edición transporte
-- alumno"): lugar, cuotatrans, conductor.
-- =====================================================================

alter table public.inscripciones
  add column if not exists lugar      text,
  add column if not exists cuotatrans integer,
  add column if not exists conductor  text;

-- Que la API reconozca las columnas nuevas de inmediato.
notify pgrst, 'reload schema';
