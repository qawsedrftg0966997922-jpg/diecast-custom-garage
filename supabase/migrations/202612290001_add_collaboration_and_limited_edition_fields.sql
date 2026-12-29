-- Add structured collaboration and limited-edition metadata to the 1:64 catalog.
alter table public.dcg_model_catalog
  add column if not exists collaboration_partner text,
  add column if not exists edition_type text,
  add column if not exists limited_quantity integer,
  add column if not exists release_channel text;

alter table public.dcg_model_catalog
  drop constraint if exists dcg_model_catalog_limited_quantity_positive;
alter table public.dcg_model_catalog
  add constraint dcg_model_catalog_limited_quantity_positive
  check (limited_quantity is null or limited_quantity > 0);

comment on column public.dcg_model_catalog.collaboration_partner is '聯名合作對象；與模型製造品牌分開記錄';
comment on column public.dcg_model_catalog.edition_type is '版本標籤，例如聯名限量、原廠限量、活動限定、特殊版本';
comment on column public.dcg_model_catalog.limited_quantity is '官方公開的限量生產數量；未知時保持 NULL';
comment on column public.dcg_model_catalog.release_channel is '限定販售通路或發行方式';
