drop policy if exists "DCG users create own marketplace listings" on public.dcg_marketplace_listings;
create policy "DCG users create own marketplace listings"
  on public.dcg_marketplace_listings for insert to authenticated
  with check (
    (
      user_id = (select auth.uid())
      and status = '刊登中'
    )
    or (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin')
  );
