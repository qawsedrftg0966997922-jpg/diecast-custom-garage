-- Official product-source and image-license tracking for the 1:64 catalog.
alter table public.dcg_model_catalog
  add column if not exists official_source_url text,
  add column if not exists image_license_status text not null default '待確認',
  add column if not exists image_license_note text,
  add column if not exists image_checked_at timestamptz;

alter table public.dcg_model_catalog
  drop constraint if exists dcg_model_catalog_image_license_status_check;
alter table public.dcg_model_catalog
  add constraint dcg_model_catalog_image_license_status_check
  check (image_license_status in ('待確認','已取得官方授權','僅可連結官方來源','不可使用'));

comment on column public.dcg_model_catalog.official_source_url is '經核對的品牌官方產品來源頁；不得填入推測網址';
comment on column public.dcg_model_catalog.image_license_status is '圖片使用狀態：待確認、已取得官方授權、僅可連結官方來源、不可使用';
comment on column public.dcg_model_catalog.image_license_note is '圖片授權核對紀錄或品牌政策備註';
comment on column public.dcg_model_catalog.image_checked_at is '最近一次核對圖片來源／授權的時間';

update public.dcg_model_catalog
set official_source_url = source_url
where official_source_url is null
  and source_url ~* '^https?://([^/]+\\.)?minigt\\.tsm-models\\.com/'
  and brand in ('Mini GT','KAIDOHOUSE x MINI GT');

update public.dcg_model_catalog
set official_source_url = source_url
where official_source_url is null
  and source_url ~* '^https?://([^/]+\\.)?tarmacworks\\.com/'
  and brand = 'Tarmac Works';

update public.dcg_model_catalog
set official_source_url = source_url
where official_source_url is null
  and source_url ~* '^https?://([^/]+\\.)?inno-models\\.com/'
  and brand = 'INNO64';

update public.dcg_model_catalog
set image_license_note = case
  when brand in ('Mini GT','KAIDOHOUSE x MINI GT') then 'TSM-Model Media Center 為受限資料庫；須註冊審核。官方保留照片及素材著作權，取得帳號不等於取得任意使用授權。'
  when brand = 'Tarmac Works' then '目前未核實到可直接複製或熱連結官方圖片的公開授權條款；先保留官方產品來源頁。'
  when brand = 'INNO64' then '圖片使用政策尚待官方確認；先保留已核實的官方產品來源頁。'
  else image_license_note
end
where brand in ('Mini GT','KAIDOHOUSE x MINI GT','Tarmac Works','INNO64')
  and image_license_note is null;
