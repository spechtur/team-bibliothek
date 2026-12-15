-- Team-Bibliothek: Grundschema
-- members = Teamliste, books = Exemplare, tags = Themen/Regale,
-- loans = Ausleihen (offen = returned_at ist leer), notes = Notizen, ratings = Sterne

create table public.members (
  id bigint generated always as identity primary key,
  name text not null unique check (length(trim(name)) > 0),
  active boolean not null default true,
  created_at timestamptz not null default now()
);

create table public.books (
  id bigint generated always as identity primary key,
  isbn text,
  title text not null check (length(trim(title)) > 0),
  authors text,
  year text,
  publisher text,
  cover_url text,
  owner_id bigint references public.members(id) on delete set null,
  archived boolean not null default false,
  created_at timestamptz not null default now()
);
create index books_owner_idx on public.books(owner_id);
create index books_isbn_idx on public.books(isbn);

create table public.tags (
  id bigint generated always as identity primary key,
  name text not null unique check (length(trim(name)) > 0)
);

create table public.book_tags (
  book_id bigint not null references public.books(id) on delete cascade,
  tag_id bigint not null references public.tags(id) on delete cascade,
  primary key (book_id, tag_id)
);
create index book_tags_tag_idx on public.book_tags(tag_id);

create table public.loans (
  id bigint generated always as identity primary key,
  book_id bigint not null references public.books(id) on delete cascade,
  member_id bigint not null references public.members(id) on delete restrict,
  taken_at timestamptz not null default now(),
  returned_at timestamptz
);
-- Höchstens eine offene Ausleihe pro Buch: Wer zu spät klickt, bekommt einen Fehler.
create unique index loans_one_open_per_book on public.loans(book_id) where returned_at is null;
create index loans_member_idx on public.loans(member_id);

create table public.notes (
  id bigint generated always as identity primary key,
  book_id bigint not null references public.books(id) on delete cascade,
  member_id bigint not null references public.members(id) on delete restrict,
  text text not null check (length(trim(text)) > 0),
  created_at timestamptz not null default now()
);
create index notes_book_idx on public.notes(book_id);
create index notes_member_idx on public.notes(member_id);

create table public.ratings (
  book_id bigint not null references public.books(id) on delete cascade,
  member_id bigint not null references public.members(id) on delete cascade,
  stars smallint not null check (stars between 1 and 5),
  updated_at timestamptz not null default now(),
  primary key (book_id, member_id)
);
create index ratings_member_idx on public.ratings(member_id);

-- Zugriffsschutz: Rolle "anon" (nicht angemeldet) darf gar nichts.
do $$
declare t text;
begin
  foreach t in array array['members','books','tags','book_tags','loans','notes','ratings'] loop
    execute format('alter table public.%I enable row level security', t);
    execute format('revoke all on public.%I from anon', t);
    execute format('create policy "team_all" on public.%I for all to authenticated using (true) with check (true)', t);
  end loop;
end $$;
