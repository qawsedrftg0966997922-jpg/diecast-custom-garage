-- Private cloud backup for DCG workshop work photos.
-- Each authenticated member can access only objects under their own UUID folder.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'dcg-workshop-photos',
  'dcg-workshop-photos',
  false,
  15728640,
  array['image/jpeg','image/png','image/webp']
)
on conflict (id) do update
set public = false,
    file_size_limit = 15728640,
    allowed_mime_types = array['image/jpeg','image/png','image/webp'];

create table if not exists public.dcg_workshop_photos (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  work_key text not null check (char_length(work_key) between 1 and 120),
  work_name text not null default '' check (char_length(work_name) <= 160),
  photo_slot text not null check (photo_slot in ('before','during','after')),
  file_name text not null default '' check (char_length(file_name) <= 255),
  mime_type text not null check (mime_type in ('image/jpeg','image/png','image/webp')),
  file_size bigint not null check (file_size > 0 and file_size <= 15728640),
  storage_path text not null unique,
  updated_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  constraint dcg_workshop_photos_owner_work_slot_unique unique (user_id, work_key, photo_slot)
);
create index if not exists dcg_workshop_photos_user_updated_idx
  on public.dcg_workshop_photos (user_id, updated_at desc);
alter table public.dcg_workshop_photos enable row level security;
drop policy if exists "DCG workshop photos owner read" on public.dcg_workshop_photos;
create policy "DCG workshop photos owner read" on public.dcg_workshop_photos
  for select to authenticated using (user_id = (select auth.uid()));
drop policy if exists "DCG workshop photos owner insert" on public.dcg_workshop_photos;
create policy "DCG workshop photos owner insert" on public.dcg_workshop_photos
  for insert to authenticated with check (user_id = (select auth.uid()));
drop policy if exists "DCG workshop photos owner update" on public.dcg_workshop_photos;
create policy "DCG workshop photos owner update" on public.dcg_workshop_photos
  for update to authenticated using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));
drop policy if exists "DCG workshop photos owner delete" on public.dcg_workshop_photos;
create policy "DCG workshop photos owner delete" on public.dcg_workshop_photos
  for delete to authenticated using (user_id = (select auth.uid()));
grant select, insert, update, delete on public.dcg_workshop_photos to authenticated;

drop policy if exists "DCG workshop photo storage owner read" on storage.objects;
create policy "DCG workshop photo storage owner read" on storage.objects
  for select to authenticated
  using (bucket_id = 'dcg-workshop-photos' and (storage.foldername(name))[1] = (select auth.uid())::text);
drop policy if exists "DCG workshop photo storage owner upload" on storage.objects;
create policy "DCG workshop photo storage owner upload" on storage.objects
  for insert to authenticated
  with check (bucket_id = 'dcg-workshop-photos' and (storage.foldername(name))[1] = (select auth.uid())::text);
drop policy if exists "DCG workshop photo storage owner update" on storage.objects;
create policy "DCG workshop photo storage owner update" on storage.objects
  for update to authenticated
  using (bucket_id = 'dcg-workshop-photos' and (storage.foldername(name))[1] = (select auth.uid())::text)
  with check (bucket_id = 'dcg-workshop-photos' and (storage.foldername(name))[1] = (select auth.uid())::text);
drop policy if exists "DCG workshop photo storage owner delete" on storage.objects;
create policy "DCG workshop photo storage owner delete" on storage.objects
  for delete to authenticated
  using (bucket_id = 'dcg-workshop-photos' and (storage.foldername(name))[1] = (select auth.uid())::text);
