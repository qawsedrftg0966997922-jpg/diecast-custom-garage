-- Diecast Custom Garage - member collection table
-- Run this script once in Supabase Dashboard > SQL Editor > New query.

create table if not exists public.dcg_collections (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null check (char_length(trim(name)) between 1 and 100),
  brand text not null default '其他',
  scale text not null default '1:64',
  status text not null default '已入手'
    check (status in ('已入手', '想收', '預購中', '已出清')),
  price numeric(10, 2) null check (price is null or price >= 0),
  purchase_date date null,
  notes text not null default '',
  is_public boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists dcg_collections_user_created_idx
  on public.dcg_collections (user_id, created_at desc);

create index if not exists dcg_collections_public_user_idx
  on public.dcg_collections (user_id)
  where is_public = true;

alter table public.dcg_collections enable row level security;

drop policy if exists "Members can read own and public collections" on public.dcg_collections;
create policy "Members can read own and public collections"
  on public.dcg_collections
  for select
  using (auth.uid() = user_id or is_public = true);

drop policy if exists "Members can add own collections" on public.dcg_collections;
create policy "Members can add own collections"
  on public.dcg_collections
  for insert
  to authenticated
  with check (auth.uid() = user_id);

drop policy if exists "Members can update own collections" on public.dcg_collections;
create policy "Members can update own collections"
  on public.dcg_collections
  for update
  to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "Members can delete own collections" on public.dcg_collections;
create policy "Members can delete own collections"
  on public.dcg_collections
  for delete
  to authenticated
  using (auth.uid() = user_id);

grant select on public.dcg_collections to anon, authenticated;
grant insert, update, delete on public.dcg_collections to authenticated;

-- Optional: keep updated_at current when a record is edited.
create or replace function public.dcg_set_collection_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists dcg_collections_updated_at on public.dcg_collections;
create trigger dcg_collections_updated_at
before update on public.dcg_collections
for each row execute function public.dcg_set_collection_updated_at();
