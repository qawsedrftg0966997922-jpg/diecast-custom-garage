-- DCG collection detail expansion and private image storage
-- Applied to Supabase project fevdtmokwtvgqhwrnotu on 2026-12-18.
alter table public.dcg_collections
  add column if not exists series text not null default '',
  add column if not exists color_version text not null default '',
  add column if not exists is_limited boolean not null default false,
  add column if not exists condition_note text not null default '',
  add column if not exists box_condition text not null default '',
  add column if not exists purchase_store text not null default '',
  add column if not exists market_price numeric(10,2) null check (market_price is null or market_price >= 0),
  add column if not exists personal_rating smallint null check (personal_rating is null or personal_rating between 1 and 5),
  add column if not exists duplicate_count integer not null default 1 check (duplicate_count >= 1),
  add column if not exists photo_path text not null default '';

create index if not exists dcg_collections_brand_series_idx
  on public.dcg_collections (brand, series);

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('dcg-collection-photos', 'dcg-collection-photos', false, 5242880, array['image/jpeg','image/png','image/webp'])
on conflict (id) do update
set public = false,
    file_size_limit = 5242880,
    allowed_mime_types = array['image/jpeg','image/png','image/webp'];

drop policy if exists "DCG collection photo owner read" on storage.objects;
create policy "DCG collection photo owner read"
on storage.objects for select to authenticated
using (bucket_id = 'dcg-collection-photos' and (storage.foldername(name))[1] = (select auth.uid())::text);

drop policy if exists "DCG collection photo owner upload" on storage.objects;
create policy "DCG collection photo owner upload"
on storage.objects for insert to authenticated
with check (bucket_id = 'dcg-collection-photos' and (storage.foldername(name))[1] = (select auth.uid())::text);

drop policy if exists "DCG collection photo owner update" on storage.objects;
create policy "DCG collection photo owner update"
on storage.objects for update to authenticated
using (bucket_id = 'dcg-collection-photos' and (storage.foldername(name))[1] = (select auth.uid())::text)
with check (bucket_id = 'dcg-collection-photos' and (storage.foldername(name))[1] = (select auth.uid())::text);

drop policy if exists "DCG collection photo owner delete" on storage.objects;
create policy "DCG collection photo owner delete"
on storage.objects for delete to authenticated
using (bucket_id = 'dcg-collection-photos' and (storage.foldername(name))[1] = (select auth.uid())::text);
