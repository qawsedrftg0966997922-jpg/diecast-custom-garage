drop policy if exists "DCG collection photos public read when shared" on storage.objects;
create policy "DCG collection photos public read when shared"
 on storage.objects for select to anon, authenticated
 using (
  bucket_id = 'dcg-collection-photos'
  and (
   exists (
    select 1 from public.dcg_collections c
    where c.photo_path = storage.objects.name and c.is_public = true
   )
   or exists (
    select 1 from public.dcg_collection_photos p
    join public.dcg_collections c on c.id = p.collection_id
    where p.photo_path = storage.objects.name and c.is_public = true
   )
  )
 );