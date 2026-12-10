-- Döner Clicker: Datenbank für Konten, Cloud-Spielstand und Rangliste
-- Einmal im Supabase SQL Editor ausführen (Dashboard -> SQL Editor -> New query -> einfügen -> Run).

create table if not exists public.saves (
  user_id    uuid primary key references auth.users (id) on delete cascade,
  data       jsonb not null,
  updated_at timestamptz not null default now()
);

create table if not exists public.leaderboard (
  user_id    uuid primary key references auth.users (id) on delete cascade,
  username   text not null check (char_length(username) between 3 and 16 and username ~ '^[A-Za-z0-9_ÄÖÜäöüß-]+$'),
  all_time   double precision not null default 0 check (all_time >= 0),
  dps        double precision not null default 0 check (dps >= 0),
  prestige   integer not null default 0 check (prestige >= 0),
  updated_at timestamptz not null default now()
);

create unique index if not exists leaderboard_username_ci on public.leaderboard (lower(username));
create index if not exists leaderboard_all_time_idx on public.leaderboard (all_time desc);
create index if not exists leaderboard_dps_idx on public.leaderboard (dps desc);
create index if not exists leaderboard_prestige_idx on public.leaderboard (prestige desc);

alter table public.saves enable row level security;
alter table public.leaderboard enable row level security;

-- Spielstand: nur der Besitzer darf lesen und schreiben
drop policy if exists "saves_select_own" on public.saves;
drop policy if exists "saves_insert_own" on public.saves;
drop policy if exists "saves_update_own" on public.saves;
create policy "saves_select_own" on public.saves for select to authenticated using (auth.uid() = user_id);
create policy "saves_insert_own" on public.saves for insert to authenticated with check (auth.uid() = user_id);
create policy "saves_update_own" on public.saves for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- Rangliste: alle dürfen lesen (auch ohne Anmeldung, für die Namensprüfung), schreiben nur der Besitzer
drop policy if exists "lb_select_all" on public.leaderboard;
drop policy if exists "lb_insert_own" on public.leaderboard;
drop policy if exists "lb_update_own" on public.leaderboard;
create policy "lb_select_all" on public.leaderboard for select to anon, authenticated using (true);
create policy "lb_insert_own" on public.leaderboard for insert to authenticated
  with check (auth.uid() = user_id and all_time = 0 and dps = 0 and prestige = 0);
create policy "lb_update_own" on public.leaderboard for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);

grant select on public.leaderboard to anon, authenticated;
grant insert, update on public.leaderboard to authenticated;
grant select, insert, update on public.saves to authenticated;


-- =====================================================================
-- Schutz der Rangliste (grobe Plausibilitätsprüfung)
-- Der Browser meldet seine Punkte selbst. Dieser Trigger begrenzt, wie schnell Werte
-- steigen dürfen, und verhindert absurde Eingaben (z. B. 1e300 per Konsole).
-- Er ersetzt KEINE echte Spielberechnung auf dem Server: wer gezielt trickst, kann
-- langsam trotzdem schummeln. Für Spaßrunden mit Freunden reicht das.
-- =====================================================================
create or replace function public.lb_guard() returns trigger
language plpgsql as $$
declare
  el   double precision;   -- Sekunden seit dem letzten Eintrag (max. 30 Tage)
  maxd double precision;
  maxa double precision;
begin
  if tg_op = 'INSERT' then
    new.all_time := 0; new.dps := 0; new.prestige := 0; new.updated_at := now();
    return new;
  end if;

  new.user_id  := old.user_id;
  new.username := old.username;               -- Name nicht über die Rangliste änderbar
  el := greatest(1, least(extract(epoch from (now() - old.updated_at)), 2592000));

  if old.all_time = 0 then                     -- erste Meldung (z. B. Gast-Stand wird übernommen)
    maxa := 1e10; maxd := 2e8;
  else
    maxd := old.all_time * 0.02 + 100;         -- Produktion pro Sekunde im Verhältnis zum bisherigen Gesamtwert
    -- Klickwahn + Handschuhe können kurz sehr hohe Gewinne bringen, daher großzügiger Faktor
    maxa := old.all_time + el * (100 + 100000 * greatest(least(new.dps, maxd), old.dps));
  end if;

  if new.all_time is null or new.all_time <> new.all_time then new.all_time := old.all_time; end if;  -- NaN
  if new.dps is null or new.dps <> new.dps then new.dps := 0; end if;

  new.all_time := greatest(0, least(new.all_time, maxa, 1e60));
  new.dps      := greatest(0, least(new.dps, maxd, new.all_time * 0.02 + 100));
  new.prestige := greatest(0, least(new.prestige, floor(cbrt(new.all_time / 1e12))::int));
  new.updated_at := now();
  return new;
end $$;

drop trigger if exists lb_guard_trg on public.leaderboard;
create trigger lb_guard_trg before insert or update on public.leaderboard
  for each row execute function public.lb_guard();

-- =====================================================================
-- Gruppen (Freunde): eigene Ranglisten mit Einladungscode
-- =====================================================================
create table if not exists public.groups (
  id         uuid primary key default gen_random_uuid(),
  name       text not null check (char_length(name) between 3 and 20),
  code       text not null unique check (code ~ '^[A-Z0-9]{6}$'),
  owner      uuid not null references auth.users (id) on delete cascade,
  created_at timestamptz not null default now()
);
create table if not exists public.group_members (
  group_id  uuid not null references public.groups (id) on delete cascade,
  user_id   uuid not null references auth.users (id) on delete cascade,
  joined_at timestamptz not null default now(),
  primary key (group_id, user_id)
);
create index if not exists group_members_user_idx on public.group_members (user_id);

alter table public.groups enable row level security;
alter table public.group_members enable row level security;
-- Clients dürfen die Tabellen nicht direkt ändern; alles läuft über die Funktionen unten.
revoke all on public.groups, public.group_members from anon, authenticated;

create or replace function public.is_member(p_group uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.group_members where group_id = p_group and user_id = auth.uid());
$$;

create or replace function public.create_group(p_name text) returns json
language plpgsql security definer set search_path = public as $$
declare g public.groups; c text; n int := 0;
begin
  if auth.uid() is null then raise exception 'Nicht angemeldet'; end if;
  p_name := btrim(p_name);
  if char_length(p_name) < 3 or char_length(p_name) > 20 then raise exception 'Der Gruppenname braucht 3 bis 20 Zeichen'; end if;
  if (select count(*) from public.group_members where user_id = auth.uid()) >= 5 then
    raise exception 'Du kannst höchstens in 5 Gruppen sein'; end if;
  loop
    c := upper(substr(md5(random()::text || clock_timestamp()::text), 1, 6));
    exit when not exists (select 1 from public.groups where code = c);
    n := n + 1; if n > 20 then raise exception 'Bitte noch einmal versuchen'; end if;
  end loop;
  insert into public.groups (name, code, owner) values (p_name, c, auth.uid()) returning * into g;
  insert into public.group_members (group_id, user_id) values (g.id, auth.uid());
  return json_build_object('id', g.id, 'name', g.name, 'code', g.code, 'members', 1);
end $$;

create or replace function public.join_group(p_code text) returns json
language plpgsql security definer set search_path = public as $$
declare g public.groups; m int;
begin
  if auth.uid() is null then raise exception 'Nicht angemeldet'; end if;
  select * into g from public.groups where code = upper(btrim(p_code));
  if not found then raise exception 'Diesen Code gibt es nicht'; end if;
  if not exists (select 1 from public.group_members where group_id = g.id and user_id = auth.uid()) then
    if (select count(*) from public.group_members where user_id = auth.uid()) >= 5 then
      raise exception 'Du kannst höchstens in 5 Gruppen sein'; end if;
    if (select count(*) from public.group_members where group_id = g.id) >= 50 then
      raise exception 'Diese Gruppe ist voll (50 Mitglieder)'; end if;
    insert into public.group_members (group_id, user_id) values (g.id, auth.uid());
  end if;
  select count(*) into m from public.group_members where group_id = g.id;
  return json_build_object('id', g.id, 'name', g.name, 'code', g.code, 'members', m);
end $$;

create or replace function public.leave_group(p_group uuid) returns void
language plpgsql security definer set search_path = public as $$
begin
  delete from public.group_members where group_id = p_group and user_id = auth.uid();
  if not exists (select 1 from public.group_members where group_id = p_group) then
    delete from public.groups where id = p_group;
  end if;
end $$;

create or replace function public.my_groups() returns json
language sql stable security definer set search_path = public as $$
  select coalesce(json_agg(json_build_object('id', g.id, 'name', g.name, 'code', g.code,
           'members', (select count(*) from public.group_members x where x.group_id = g.id)) order by g.created_at), '[]'::json)
  from public.groups g join public.group_members m on m.group_id = g.id and m.user_id = auth.uid();
$$;

create or replace function public.group_board(p_group uuid)
returns table (user_id uuid, username text, all_time double precision, dps double precision, prestige integer)
language sql stable security definer set search_path = public as $$
  select l.user_id, l.username, l.all_time, l.dps, l.prestige
  from public.group_members m join public.leaderboard l on l.user_id = m.user_id
  where m.group_id = p_group and public.is_member(p_group);
$$;

revoke all on function public.is_member(uuid), public.create_group(text), public.join_group(text),
  public.leave_group(uuid), public.my_groups(), public.group_board(uuid) from public, anon;
grant execute on function public.create_group(text), public.join_group(text), public.leave_group(uuid),
  public.my_groups(), public.group_board(uuid) to authenticated;
