-- Ejecuta este archivo completo en Supabase > SQL Editor.
create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text,
  role text not null default 'user' check (role in ('user','admin')),
  created_at timestamptz default now()
);
create table public.content (
  id bigint generated always as identity primary key,
  kind text not null check (kind in ('video','curso','libro','app')),
  title text not null check (char_length(title) between 1 and 200),
  url text not null check (url ~* '^https?://'),
  created_at timestamptz default now()
);
create table public.study_marks (
  user_id uuid not null references auth.users(id) on delete cascade default auth.uid(),
  ref text not null,
  hl smallint check (hl between 0 and 4),
  note text default '',
  words jsonb not null default '{}'::jsonb,
  updated_at timestamptz default now(),
  primary key (user_id, ref)
);
create table public.study_names (
  user_id uuid primary key references auth.users(id) on delete cascade default auth.uid(),
  names jsonb not null
);

create or replace function public.is_admin() returns boolean
language sql security definer set search_path = public stable as
$$ select exists(select 1 from public.profiles where id = auth.uid() and role = 'admin') $$;

create or replace function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public as
$$ begin insert into public.profiles(id, email) values (new.id, new.email); return new; end $$;
create trigger on_auth_user_created after insert on auth.users
for each row execute function public.handle_new_user();

alter table public.profiles enable row level security;
alter table public.content enable row level security;
alter table public.study_marks enable row level security;
alter table public.study_names enable row level security;

create policy "ver mi perfil" on public.profiles for select using (auth.uid() = id);
create policy "contenido visible para todos" on public.content for select using (true);
create policy "admin publica" on public.content for insert with check (public.is_admin());
create policy "admin edita" on public.content for update using (public.is_admin()) with check (public.is_admin());
create policy "admin borra" on public.content for delete using (public.is_admin());
create policy "mis marcas" on public.study_marks for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "mis nombres" on public.study_names for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- Hazte administrador DESPUÉS de crear tu cuenta en la app (cambia el correo):
-- update public.profiles set role = 'admin' where email = 'tu@correo.com';

-- Paralelos creados por el administrador (si ya ejecutaste lo anterior, ejecuta solo este bloque)
create table if not exists public.parallels (
  id bigint generated always as identity primary key,
  grp text not null check (grp in ('E','A','N')),
  title text not null check (char_length(title) between 1 and 200),
  refs jsonb not null,
  created_at timestamptz default now()
);
alter table public.parallels enable row level security;
create policy "paralelos visibles" on public.parallels for select using (true);
create policy "admin agrega paralelos" on public.parallels for insert with check (public.is_admin());
create policy "admin borra paralelos" on public.parallels for delete using (public.is_admin());

-- Estudios de tema (personales) y banco de imágenes del versículo del día
create table if not exists public.studies (
  user_id uuid not null references auth.users(id) on delete cascade default auth.uid(),
  id text not null,
  title text not null default '',
  body text not null default '',
  updated_at timestamptz default now(),
  primary key (user_id, id)
);
alter table public.studies enable row level security;
create policy "mis estudios" on public.studies for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

create table if not exists public.backgrounds (
  id bigint generated always as identity primary key,
  path text not null,
  url text not null check (url ~* '^https://'),
  pos text not null default 'c' check (pos in ('c','t','b')),
  created_at timestamptz default now()
);
alter table public.backgrounds enable row level security;
create policy "fondos visibles" on public.backgrounds for select using (true);
create policy "admin agrega fondos" on public.backgrounds for insert with check (public.is_admin());
create policy "admin borra fondos" on public.backgrounds for delete using (public.is_admin());

insert into storage.buckets (id, name, public) values ('fondos', 'fondos', true) on conflict (id) do nothing;
create policy "fondos lectura" on storage.objects for select using (bucket_id = 'fondos');
create policy "fondos admin sube" on storage.objects for insert with check (bucket_id = 'fondos' and public.is_admin());
create policy "fondos admin borra" on storage.objects for delete using (bucket_id = 'fondos' and public.is_admin());

-- Imágenes con versículo propio, citas en imágenes e ilustraciones de pasajes
-- (si ya ejecutaste lo anterior, ejecuta solo este bloque)
alter table public.backgrounds add column if not exists ref text;
alter table public.backgrounds drop constraint if exists backgrounds_pos_check;
alter table public.backgrounds add constraint backgrounds_pos_check check (pos in ('c','t','b','n'));
create policy "admin edita fondos" on public.backgrounds for update using (public.is_admin()) with check (public.is_admin());

create table if not exists public.illustrations (
  id bigint generated always as identity primary key,
  b smallint not null check (b between 0 and 65),
  c smallint not null,
  v1 smallint not null,
  v2 smallint not null,
  title text not null default '',
  note text not null default '',
  path text not null,
  url text not null check (url ~* '^https://'),
  created_at timestamptz default now()
);
alter table public.illustrations enable row level security;
create policy "ilustraciones visibles" on public.illustrations for select using (true);
create policy "admin agrega ilustraciones" on public.illustrations for insert with check (public.is_admin());
create policy "admin borra ilustraciones" on public.illustrations for delete using (public.is_admin());
