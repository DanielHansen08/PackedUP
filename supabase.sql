-- =====================================================
-- PackedUp: tabel til tilmeldinger
-- Kør hele filen i Supabase: SQL Editor -> New query -> indsæt -> Run
-- =====================================================

-- 1) Tabellen
create table if not exists public.tilmeldinger (
  id          uuid primary key default gen_random_uuid(),
  oprettet    timestamptz not null default now(),
  navn        text not null check (char_length(navn) between 1 and 100),
  email       text not null check (char_length(email) between 3 and 200 and email like '%_@_%'),
  boks        text not null check (boks in ('Basis', 'Stor', 'Sporty', 'Allergi')),
  dage        text not null check (char_length(dage) between 3 and 40),
  antal_dage  int  not null check (antal_dage between 1 and 5),
  allergier   text check (char_length(allergier) <= 300),
  by_skole    text check (char_length(by_skole) <= 100)
);

-- 2) Samme e-mail kan kun skrive sig op én gang
create unique index if not exists tilmeldinger_email_unik
  on public.tilmeldinger (lower(email));

-- 3) Sikkerhed: slå Row Level Security til
--    Uden en "select"-regel kan ingen udefra LÆSE tilmeldingerne.
--    Du ser dem selv i Table Editor, fordi du er logget ind som ejer.
alter table public.tilmeldinger enable row level security;

-- 4) Besøgende på hjemmesiden må kun TILFØJE en tilmelding
drop policy if exists "Besøgende kan skrive sig op" on public.tilmeldinger;
create policy "Besøgende kan skrive sig op"
  on public.tilmeldinger
  for insert
  to anon
  with check (char_length(navn) > 0);

grant insert on public.tilmeldinger to anon;
