-- DCG optional poll image uploads. Publicly viewable; authenticated members can manage only their own folder.
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values('dcg-poll-images','dcg-poll-images',true,3145728,array['image/jpeg','image/png','image/webp'])
on conflict(id) do update set public=true,file_size_limit=3145728,allowed_mime_types=array['image/jpeg','image/png','image/webp'];
drop policy if exists "DCG poll images public read" on storage.objects;
create policy "DCG poll images public read" on storage.objects for select to anon,authenticated using(bucket_id='dcg-poll-images');
drop policy if exists "DCG members upload own poll images" on storage.objects;
create policy "DCG members upload own poll images" on storage.objects for insert to authenticated with check(bucket_id='dcg-poll-images' and (storage.foldername(name))[1]=(select auth.uid())::text);
drop policy if exists "DCG members update own poll images" on storage.objects;
create policy "DCG members update own poll images" on storage.objects for update to authenticated using(bucket_id='dcg-poll-images' and (storage.foldername(name))[1]=(select auth.uid())::text) with check(bucket_id='dcg-poll-images' and (storage.foldername(name))[1]=(select auth.uid())::text);
drop policy if exists "DCG members delete own poll images" on storage.objects;
create policy "DCG members delete own poll images" on storage.objects for delete to authenticated using(bucket_id='dcg-poll-images' and (storage.foldername(name))[1]=(select auth.uid())::text);
