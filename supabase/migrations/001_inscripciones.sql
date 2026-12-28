-- =====================================================================
-- Tabla de inscripciones para la nueva gestión.
-- Proyecto Supabase: el MISMO de la app "control".
--
-- NO se aplica sola: ejecutar en Supabase → SQL Editor después de revisar
-- docs/CONSIDERACIONES.md. No modifica ninguna tabla existente de control.
-- =====================================================================

create table if not exists public.inscripciones (
  id               bigint generated always as identity primary key,
  gestion          integer     not null check (gestion between 2020 and 2100),
  tipo             text        not null default 'NUEVO'
                               check (tipo in ('NUEVO', 'ANTIGUO')),
  -- Curso con el nombre de tabla de control (PKINDER, 1BASICO … 6SECUN)
  curso            text        not null check (curso in (
                     'PKINDER','KINDER',
                     '1BASICO','2BASICO','3BASICO','4BASICO','5BASICO','6BASICO',
                     '1SECUN','2SECUN','3SECUN','4SECUN','5SECUN','6SECUN')),
  -- Código corto, el mismo que ingresos_egresos.curso (PK, 1P … 6S)
  codigo_curso     text        not null,
  -- Número correlativo del alumno en su curso y gestión (1, 2, 3 …)
  numero           integer     not null check (numero > 0),
  nombre           text        not null,
  ci               text        not null default '',
  fecha_nacimiento date,
  -- Teléfono del propio alumno (el de los responsables va en "telefono")
  telefono_alumno  text        not null default '',
  -- Mismo formato que la columna "telefono" de las tablas de curso:
  -- [{"responsable": "..."}, {"telefono": "..."}]
  telefono         jsonb       not null default '[]'::jsonb,
  domicilio        text        not null default '',
  -- true si el alumno usará el transporte escolar
  usa_transporte   boolean     not null default false,
  cuota            numeric(10,2) not null default 0 check (cuota >= 0),
  estado           text        not null default 'Pendiente'
                               check (estado in ('Pendiente','Inscrito','Anulado')),
  observaciones    text        not null default '',
  -- Identificación del alumno en control (solo tipo ANTIGUO)
  curso_anterior   text,
  numero_anterior  integer,
  creado_en        timestamptz not null default now(),
  creado_por       uuid        default auth.uid() references auth.users(id),
  check (tipo = 'NUEVO' or (curso_anterior is not null and numero_anterior is not null))
);

create index if not exists inscripciones_gestion_curso_idx
  on public.inscripciones (gestion, curso);

-- El número no se repite dentro del curso; el de un anulado no se reutiliza.
create unique index if not exists inscripciones_numero_unico
  on public.inscripciones (gestion, curso, numero);

-- Un alumno antiguo solo puede tener una inscripción activa por gestión.
create unique index if not exists inscripciones_antiguo_unico
  on public.inscripciones (gestion, curso_anterior, numero_anterior)
  where tipo = 'ANTIGUO' and estado <> 'Anulado';

-- Un C.I. solo puede tener una inscripción activa por gestión.
create unique index if not exists inscripciones_ci_unico
  on public.inscripciones (gestion, ci)
  where ci <> '' and estado <> 'Anulado';

-- ---------------------------------------------------------------------
-- Seguridad (RLS): solo usuarios autenticados (los mismos de control).
-- Ajustar si se quiere que solo el rol 'admin' (app_metadata.role) anule.
-- ---------------------------------------------------------------------
alter table public.inscripciones enable row level security;

drop policy if exists "inscripciones_select" on public.inscripciones;
create policy "inscripciones_select" on public.inscripciones
  for select to authenticated using (true);

drop policy if exists "inscripciones_insert" on public.inscripciones;
create policy "inscripciones_insert" on public.inscripciones
  for insert to authenticated with check (true);

drop policy if exists "inscripciones_update" on public.inscripciones;
create policy "inscripciones_update" on public.inscripciones
  for update to authenticated using (true) with check (true);

-- Sin política de DELETE: las inscripciones se anulan (estado = 'Anulado'),
-- no se borran.
