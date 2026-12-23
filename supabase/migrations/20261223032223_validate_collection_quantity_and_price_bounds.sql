alter table public.dcg_collections
  drop constraint if exists dcg_collections_duplicate_count_check,
  drop constraint if exists dcg_collections_price_check;
alter table public.dcg_collections
  add constraint dcg_collections_duplicate_count_check
    check (duplicate_count between 1 and 999),
  add constraint dcg_collections_price_check
    check (price is null or price >= 0);