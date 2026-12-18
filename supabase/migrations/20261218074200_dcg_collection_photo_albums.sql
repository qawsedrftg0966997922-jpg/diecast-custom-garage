-- DCG collection photo albums
create table if not exists public.dcg_collection_photos (
 id uuid primary key default gen_random_uuid(),
 collection_id uuid not null references public.dcg_collections(id) on delete cascade,
 user_id uuid not null references auth.users(id) on delete cascade,
 photo_path text not null,
 caption text not null default '' check (char_length(caption) <= 300),
 sort_order integer not null default 0 check (sort_order >= 0),
 created_at timestamptz not null default now(),
 constraint dcg_collection_photos_path_unique unique (photo_path)
);
create index if not exists dcg_collection_photos_collection_sort_idx
 on public.dcg_collection_photos(collection_id, sort_order, created_at);
create index if not exists dcg_collection_photos_user_idx
 on public.dcg_collection_photos(user_id, created_at desc);
alter table public.dcg_collection_photos enable row level security;
drop policy if exists "DCG collection gallery visible to owner or public" on public.dcg_collection_photos;
create policy "DCG collection gallery visible to owner or public"
 on public.dcg_collection_photos for select to anon, authenticated
 using (
  user_id = (select auth.uid())
  or exists (
   select 1 from public.dcg_collections c
   where c.id = collection_id and c.user_id = dcg_collection_photos.user_id and c.is_public = true
  )
 );
drop policy if exists "DCG members add photos to own collections" on public.dcg_collection_photos;
create policy "DCG members add photos to own collections"
 on public.dcg_collection_photos for insert to authenticated
 with check (
  user_id = (select auth.uid())
  and exists (
   select 1 from public.dcg_collections c
   where c.id = collection_id and c.user_id = (select auth.uid())
  )
 );
drop policy if exists "DCG members update photos in own collections" on public.dcg_collection_photos;
create policy "DCG members update photos in own collections"
 on public.dcg_collection_photos for update to authenticated
 using (user_id = (select auth.uid()))
 with check (
  user_id = (select auth.uid())
  and exists (
   select 1 from public.dcg_collections c
   where c.id = collection_id and c.user_id = (select auth.uid())
  )
 );
drop policy if exists "DCG members delete photos in own collections" on public.dcg_collection_photos;
create policy "DCG members delete photos in own collections"
 on public.dcg_collection_photos for delete to authenticated
 using (user_id = (select auth.uid()));
grant select on public.dcg_collection_photos to anon, authenticated;
grant insert, update, delete on public.dcg_collection_photos to authenticated;

drop policy if exists "DCG collection photos public read when shared" on storage.objects;
create policy "DCG collection photos public read when shared"
 on storage.objects for select to anon, authenticated
 using (
  bucket_id = 'dcg-collection-photos'
  and (
   exists (
    select 1 from public.dcg_collections c
    where c.photo_path = name and c.is_public = true
   )
   or exists (
    select 1 from public.dcg_collection_photos p
    join public.dcg_collections c on c.id = p.collection_id
    where p.photo_path = name and c.is_public = true
   )
  )
 );