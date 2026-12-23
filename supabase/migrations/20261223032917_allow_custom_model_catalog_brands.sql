alter table public.dcg_model_catalog
  drop constraint if exists dcg_model_catalog_brand_check;
alter table public.dcg_model_catalog
  add constraint dcg_model_catalog_brand_check
  check (char_length(btrim(brand)) between 1 and 60);
