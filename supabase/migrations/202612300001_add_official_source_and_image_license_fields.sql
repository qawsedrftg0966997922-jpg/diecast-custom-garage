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
  and source_url ~* '^https?://([^/]+\.)?minigt\.tsm-models\.com/'
  and brand in ('Mini GT','KAIDOHOUSE x MINI GT');

update public.dcg_model_catalog
set official_source_url = source_url
where official_source_url is null
  and source_url ~* '^https?://([^/]+\.)?tarmacworks\.com/'
  and brand = 'Tarmac Works';

update public.dcg_model_catalog
set official_source_url = source_url
where official_source_url is null
  and source_url ~* '^https?://([^/]+\.)?inno-models\.com/'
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


-- Verified official product-page backfill for AR Box, Kyosho and POP RACE.
update public.dcg_model_catalog
set official_source_url=source_url,
    image_license_note=coalesce(image_license_note,'AR Box 官方產品頁；圖片是否可複製或熱連結仍須依品牌授權確認。')
where brand='AR Box' and official_source_url is null
  and (source_url like 'https://armodel.com.cn/%' or source_url like 'https://www.armodel.com.cn/%');

update public.dcg_model_catalog
set official_source_url=source_url,
    image_license_note=coalesce(image_license_note,'Kyosho 官方產品頁；圖片未取得明確授權前不複製或熱連結。')
where brand='Kyosho' and official_source_url is null
  and (source_url like 'https://dc.kyosho.com/%' or source_url like 'https://rc.kyosho.com/%' or source_url like 'https://kyoshoamerica.com/%');

update public.dcg_model_catalog
set official_source_url=source_url,
    image_license_note=coalesce(image_license_note,'POP RACE 官方產品頁；圖片未取得明確授權前不複製或熱連結。')
where brand='POP RACE' and official_source_url is null
  and (source_url like 'https://www.poprace.net/%' or source_url like 'https://poprace.net/%' or source_url like 'https://poprace.jp/%' or source_url like 'https://www.poprace.jp/%');

-- Product pages are link-only until image reuse permission is explicitly confirmed.
update public.dcg_model_catalog
set image_license_status='僅可連結官方來源',
    image_license_note=coalesce(image_license_note,'僅保留品牌官方產品頁連結；未取得圖片授權，不複製、不下載後上傳、不熱連結圖片。')
where official_source_url is not null
  and btrim(official_source_url)<>''
  and image_license_status='待確認';

-- LCD Models: no matching official product-page source has been verified yet.
update public.dcg_model_catalog
set image_license_note=coalesce(image_license_note,'尚未核實可直接對應型號的品牌官方產品頁；目前來源為第三方零售／收藏資料，不標記為官方。')
where brand='LCD Models' and image_license_note is null;


-- Verified official source backfill for Hobby Japan and Johnny Lightning.
-- Hobby Japan's own product notice PDF is hosted on hobbyjapan.co.jp.
update public.dcg_model_catalog
set official_source_url=source_url,
    image_license_status='僅可連結官方來源',
    image_license_note='Hobby Japan 官方發布的產品資料 PDF；目前僅提供原廠來源連結，不代表取得圖片重製、下載或熱連結授權。',
    image_checked_at=now()
where brand='Hobby Japan'
  and source_url='https://hobbyjapan.co.jp/news/bin/info/pdf/news20190731_3.pdf'
  and official_source_url is null;

-- Round2 is the official Johnny Lightning brand owner / product publisher.
update public.dcg_model_catalog
set official_source_url=source_url,
    image_license_status='僅可連結官方來源',
    image_license_note='已核對為 Johnny Lightning 品牌官方 Round2 產品頁；目前僅提供原廠來源連結，不代表取得圖片重製、下載或熱連結授權。',
    image_checked_at=now()
where brand='Johnny Lightning'
  and source_url ~* '^https?://(www\\.)?round2corp\\.com/product/'
  and official_source_url is null;


-- Exact product matches verified against the PARA64 / Paragon official store.
update public.dcg_model_catalog
set official_source_url='https://paragonmodelstore.com/products/1-64-porsche-911-carrera-rsr-3-0-sahara-beige',
    image_license_status='僅可連結官方來源',
    image_license_note='PARA64／Paragon 官方商店產品頁；僅保留原廠商品連結，未取得圖片重製、下載或熱連結授權。',
    image_checked_at=now()
where brand='Para64' and product_number='PA-55797' and official_source_url is null;

update public.dcg_model_catalog
set official_source_url='https://paragonmodelstore.com/products/1-64-porsche-911-carrera-3-0-rsr-aurora-racing',
    image_license_status='僅可連結官方來源',
    image_license_note='PARA64／Paragon 官方商店產品頁；僅保留原廠商品連結，未取得圖片重製、下載或熱連結授權。',
    image_checked_at=now()
where brand='Para64' and product_number='PA-55798' and official_source_url is null;

-- Hobby Japan NSX (NA1) release: production quantities transcribed from
-- the official 2019-07-31 product announcement (生産予定数).
update public.dcg_model_catalog
set edition_type='原廠限量',
    limited_quantity=case product_number
      when 'HJ641006R' then 1990
      when 'HJ641006S' then 1350
      when 'HJ641006RW' then 1992
      when 'HJ641006CRW' then 1230
      when 'HJ641006RMR' then 1969
    end,
    notes=concat_ws(E'\\n',nullif(notes,''),'依 Hobby JAPAN 2019-07-31 官方商品公告所列「生產予定數」補登；此數字為公告預定生產量。'),
    image_license_status='僅可連結官方來源',
    image_license_note='官方 PDF 可作商品資料查證來源；未取得圖片授權前僅連結原始頁面，不下載、轉載或熱連結圖片。',
    image_checked_at=now()
where brand='Hobby Japan'
  and product_number in ('HJ641006R','HJ641006S','HJ641006RW','HJ641006CRW','HJ641006RMR');

-- Correct Para64 source classification: Paragon Model Store product pages
-- are not the manufacturer's official product pages. Keep them as references,
-- but do not count them as verified manufacturer-official URLs.
update public.dcg_model_catalog
set official_source_url=null,
    image_license_status='待確認',
    image_license_note='原先連結為 Paragon Model Store 商店頁，並非已核實的 JADITOYS／PARA64 原廠產品頁；保留 source_url 作為參考，官方產品來源待確認。',
    image_checked_at=now()
where brand='Para64'
  and product_number in ('PA-55797','PA-55798')
  and official_source_url like 'https://paragonmodelstore.com/products/%';

-- Additional Hobby Japan HJ64 releases verified through retailer product
-- records. These are reference sources only, not manufacturer-official pages.
insert into public.dcg_model_catalog
  (brand,product_name,product_number,series,scale,color_version,source_name,source_url,notes,status,image_url,image_license_status)
select v.brand,v.product_name,v.product_number,v.series,v.scale,v.color_version,
       v.source_name,v.source_url,v.notes,'approved','', '待確認'
from (values
 ('Hobby Japan','Toyota Land Cruiser 250 ZX First Edition RHD','HJ641081ABK','HJ64','1:64','Black','Yodobashi 商品頁','https://www.yodobashi.com/product/100000001009472990/','商品頁列出型號 HJ641081ABK；附可磁吸替換的圓燈／方燈前格柵。此來源為零售商頁，非原廠產品頁。'),
 ('Hobby Japan','Toyota Land Cruiser 250 ZX First Edition RHD','HJ641081APW','HJ64','1:64','Platinum White Pearl Mica','Yodobashi 商品頁','https://www.yodobashi.com/product/100000001009472989/','商品頁列出型號 HJ641081APW；附可磁吸替換的圓燈／方燈前格柵。此來源為零售商頁，非原廠產品頁。'),
 ('Hobby Japan','Honda Prelude 2025','HJ641085BK','HJ64','1:64','Crystal Black Pearl','HobbySearch 商品頁','https://www.1999.co.jp/eng/11239068','商品頁列出型號 HJ641085BK、1/64 比例及車色 Crystal Black Pearl。此來源為零售商頁，非原廠產品頁。')
) as v(brand,product_name,product_number,series,scale,color_version,source_name,source_url,notes)
where not exists (
 select 1 from public.dcg_model_catalog d
 where d.brand=v.brand and d.product_number=v.product_number
);
