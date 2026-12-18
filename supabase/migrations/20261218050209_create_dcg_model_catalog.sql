create table if not exists public.dcg_model_catalog (
  id uuid primary key default gen_random_uuid(),
  brand text not null check (brand in ('Tomica','Tomica Limited Vintage','Mini GT','Tarmac Works','INNO64','POP RACE','Para64','Hobby Japan','Kyosho','LCD Models','AR Box','Bburago','其他')),
  product_name text not null check (char_length(trim(product_name)) between 1 and 160),
  product_number text,
  series text,
  scale text not null default '1:64',
  release_date date,
  color_version text,
  source_name text,
  source_url text,
  notes text,
  submitted_by uuid not null references auth.users(id) on delete cascade,
  status text not null default 'pending' check (status in ('pending','approved','rejected')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint dcg_model_catalog_source_url_https check (source_url is null or source_url ~* '^https://')
);
create index if not exists dcg_model_catalog_brand_idx on public.dcg_model_catalog (brand, status);
create index if not exists dcg_model_catalog_number_idx on public.dcg_model_catalog (lower(product_number));
create index if not exists dcg_model_catalog_name_idx on public.dcg_model_catalog (lower(product_name));
alter table public.dcg_model_catalog enable row level security;
drop policy if exists "DCG catalog approved rows are public" on public.dcg_model_catalog;
create policy "DCG catalog approved rows are public" on public.dcg_model_catalog for select to anon, authenticated using (status = 'approved' or (select auth.uid()) = submitted_by);
drop policy if exists "DCG members submit pending catalog rows" on public.dcg_model_catalog;
create policy "DCG members submit pending catalog rows" on public.dcg_model_catalog for insert to authenticated with check ((select auth.uid()) = submitted_by and status = 'pending');
drop policy if exists "DCG members edit own pending catalog rows" on public.dcg_model_catalog;
create policy "DCG members edit own pending catalog rows" on public.dcg_model_catalog for update to authenticated using ((select auth.uid()) = submitted_by and status = 'pending') with check ((select auth.uid()) = submitted_by and status = 'pending');
drop policy if exists "DCG members delete own pending catalog rows" on public.dcg_model_catalog;
create policy "DCG members delete own pending catalog rows" on public.dcg_model_catalog for delete to authenticated using ((select auth.uid()) = submitted_by and status = 'pending');
grant select on public.dcg_model_catalog to anon;
grant select, insert, update, delete on public.dcg_model_catalog to authenticated;