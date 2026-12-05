-- =============================================================================
-- Shōgi · Supabase · 3: actividad periódica para que el proyecto no se pause.
-- Ejecutar en SQL Editor → New query → pegar → Run. Es idempotente.
--
-- El plan gratuito pausa los proyectos con poca actividad. El workflow
-- "Mantener Supabase activo" de GitHub llama a diario a keepalive_ping(), que
-- escribe en esta tabla de una sola fila (una escritura real en la base de
-- datos). No guarda ni expone ningún dato de usuarios.
-- =============================================================================

create table if not exists public.keepalive (
  id integer primary key default 1 check (id = 1),
  pinged_at timestamptz not null default now(),
  pings bigint not null default 0
);

alter table public.keepalive enable row level security;
revoke all on public.keepalive from anon, authenticated;

insert into public.keepalive (id) values (1) on conflict (id) do nothing;

create or replace function public.keepalive_ping()
returns timestamptz
language sql
volatile
security definer
set search_path = ''
as $$
  update public.keepalive set pinged_at = now(), pings = pings + 1 where id = 1
  returning pinged_at;
$$;

revoke all on function public.keepalive_ping() from public;
grant execute on function public.keepalive_ping() to anon, authenticated;
