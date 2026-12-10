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
create policy "lb_insert_own" on public.leaderboard for insert to authenticated with check (auth.uid() = user_id);
create policy "lb_update_own" on public.leaderboard for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);

grant select on public.leaderboard to anon, authenticated;
grant insert, update on public.leaderboard to authenticated;
grant select, insert, update on public.saves to authenticated;
