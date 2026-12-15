-- Zusatzschutz: Nur das Team-Konto darf zugreifen.
-- Falls sich jemand Fremdes selbst registriert, ist er zwar "angemeldet", sieht aber nichts.
create schema if not exists private;
create table private.team_accounts (email text primary key);
insert into private.team_accounts values ('team@team-bibliothek.app');

create or replace function private.is_team() returns boolean
language sql stable security definer set search_path = ''
as $$ select exists (select 1 from private.team_accounts where email = (select auth.jwt() ->> 'email')) $$;
grant usage on schema private to authenticated;
grant execute on function private.is_team() to authenticated;

do $$
declare t text;
begin
  foreach t in array array['members','books','tags','book_tags','loans','notes','ratings'] loop
    execute format('drop policy "team_all" on public.%I', t);
    execute format('create policy "nur_team" on public.%I for all to authenticated using ((select private.is_team())) with check ((select private.is_team()))', t);
  end loop;
end $$;

-- Für den Wachhalter (GitHub Action): eine harmlose Funktion, die nichts verrät.
create or replace function public.ping() returns int
language sql stable set search_path = '' as $$ select 1 $$;
grant execute on function public.ping() to anon;
