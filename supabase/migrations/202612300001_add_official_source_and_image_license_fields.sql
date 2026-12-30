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


-- Verified PARA64 1:64 catalogue additions from JADITOYS official catalogue.
-- Keep LHD/RHD SKU variants separate; product photos remain link-only pending explicit permission.
insert into public.dcg_model_catalog
(brand,product_name,product_number,series,scale,color_version,source_name,source_url,official_source_url,notes,status,image_url,image_license_status,image_license_note,image_checked_at)
select v.brand,v.product_name,v.product_number,v.series,v.scale,v.color_version,v.source_name,v.source_url,v.source_url,v.notes,'approved','',
       '僅可連結官方來源','僅提供原廠型錄連結；未取得圖片重製、下載或熱連結授權，不將型錄圖片匯入 DCG。',now()
from (values
('Para64','Audi RS e-tron GT','PA-55331','PARA64 1:64','1:64','Daytona Grey LHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-audi','JADITOYS／PARA64 官方型錄列示 Audi RS e-tron GT Daytona Grey，型號 PA-55331（LHD）。'),
('Para64','Audi RS e-tron GT','PA-65331','PARA64 1:64','1:64','Daytona Grey RHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-audi','JADITOYS／PARA64 官方型錄列示 Audi RS e-tron GT Daytona Grey，型號 PA-55331（RHD）。'),
('Para64','Audi RS e-tron GT','PA-55332','PARA64 1:64','1:64','Turbo Red LHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-audi','JADITOYS／PARA64 官方型錄列示 Audi RS e-tron GT Turbo Red，型號 PA-55332（LHD）。'),
('Para64','Audi RS e-tron GT','PA-65332','PARA64 1:64','1:64','Turbo Red RHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-audi','JADITOYS／PARA64 官方型錄列示 Audi RS e-tron GT Turbo Red，型號 PA-55332（RHD）。'),
('Para64','Audi RS e-tron GT','PA-55333','PARA64 1:64','1:64','Kemora Grey LHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-audi','JADITOYS／PARA64 官方型錄列示 Audi RS e-tron GT Kemora Grey，型號 PA-55333（LHD）。'),
('Para64','Audi RS e-tron GT','PA-65333','PARA64 1:64','1:64','Kemora Grey RHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-audi','JADITOYS／PARA64 官方型錄列示 Audi RS e-tron GT Kemora Grey，型號 PA-55333（RHD）。'),
('Para64','Audi RS e-tron GT','PA-55334','PARA64 1:64','1:64','Tactical Green LHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-audi','JADITOYS／PARA64 官方型錄列示 Audi RS e-tron GT Tactical Green，型號 PA-55334（LHD）。'),
('Para64','Audi RS e-tron GT','PA-65334','PARA64 1:64','1:64','Tactical Green RHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-audi','JADITOYS／PARA64 官方型錄列示 Audi RS e-tron GT Tactical Green，型號 PA-55334（RHD）。'),
('Para64','Audi RS e-tron GT','PA-55335','PARA64 1:64','1:64','Ascari Blue LHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-audi','JADITOYS／PARA64 官方型錄列示 Audi RS e-tron GT Ascari Blue，型號 PA-55335（LHD）。'),
('Para64','Audi RS e-tron GT','PA-65335','PARA64 1:64','1:64','Ascari Blue RHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-audi','JADITOYS／PARA64 官方型錄列示 Audi RS e-tron GT Ascari Blue，型號 PA-55335（RHD）。'),
('Para64','Audi RS e-tron GT','PA-55336','PARA64 1:64','1:64','Ibis White LHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-audi','JADITOYS／PARA64 官方型錄列示 Audi RS e-tron GT Ibis White，型號 PA-55336（LHD）。'),
('Para64','Audi RS e-tron GT','PA-65336','PARA64 1:64','1:64','Ibis White RHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-audi','JADITOYS／PARA64 官方型錄列示 Audi RS e-tron GT Ibis White，型號 PA-55336（RHD）。'),
('Para64','2020 Mercedes-Maybach GLS 600','PA-55301','PARA64 1:64','1:64','Obsidian Black LHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-mercedes','JADITOYS／PARA64 官方型錄列示 2020 Mercedes-Maybach GLS 600 Obsidian Black，型號 PA-55301（LHD）。'),
('Para64','2020 Mercedes-Maybach GLS 600','PA-65301','PARA64 1:64','1:64','Obsidian Black RHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-mercedes','JADITOYS／PARA64 官方型錄列示 2020 Mercedes-Maybach GLS 600 Obsidian Black，型號 PA-55301（RHD）。'),
('Para64','2020 Mercedes-Maybach GLS 600','PA-55303','PARA64 1:64','1:64','Obsidian Black / Kalahari Gold LHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-mercedes','JADITOYS／PARA64 官方型錄列示 2020 Mercedes-Maybach GLS 600 Obsidian Black / Kalahari Gold，型號 PA-55303（LHD）。'),
('Para64','2020 Mercedes-Maybach GLS 600','PA-65303','PARA64 1:64','1:64','Obsidian Black / Kalahari Gold RHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-mercedes','JADITOYS／PARA64 官方型錄列示 2020 Mercedes-Maybach GLS 600 Obsidian Black / Kalahari Gold，型號 PA-55303（RHD）。'),
('Para64','2020 Mercedes-Maybach GLS 600','PA-55304','PARA64 1:64','1:64','Obsidian Black / Rubellite Red LHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-mercedes','JADITOYS／PARA64 官方型錄列示 2020 Mercedes-Maybach GLS 600 Obsidian Black / Rubellite Red，型號 PA-55304（LHD）。'),
('Para64','2020 Mercedes-Maybach GLS 600','PA-65304','PARA64 1:64','1:64','Obsidian Black / Rubellite Red RHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-mercedes','JADITOYS／PARA64 官方型錄列示 2020 Mercedes-Maybach GLS 600 Obsidian Black / Rubellite Red，型號 PA-55304（RHD）。'),
('Para64','2020 Mercedes-Maybach GLS 600','PA-55305','PARA64 1:64','1:64','Red LHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-mercedes','JADITOYS／PARA64 官方型錄列示 2020 Mercedes-Maybach GLS 600 Red，型號 PA-55305（LHD）。'),
('Para64','2020 Mercedes-Maybach GLS 600','PA-65305','PARA64 1:64','1:64','Red RHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-mercedes','JADITOYS／PARA64 官方型錄列示 2020 Mercedes-Maybach GLS 600 Red，型號 PA-55305（RHD）。'),
('Para64','2020 Mercedes-Maybach GLS 600','PA-55306','PARA64 1:64','1:64','Black over White LHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-mercedes','JADITOYS／PARA64 官方型錄列示 2020 Mercedes-Maybach GLS 600 Black over White，型號 PA-55306（LHD）。'),
('Para64','2020 Mercedes-Maybach GLS 600','PA-65306','PARA64 1:64','1:64','Black over White RHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-mercedes','JADITOYS／PARA64 官方型錄列示 2020 Mercedes-Maybach GLS 600 Black over White，型號 PA-55306（RHD）。'),
('Para64','2020 Mercedes-Maybach GLS 600','PA-55307','PARA64 1:64','1:64','Nardo Grey LHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-mercedes','JADITOYS／PARA64 官方型錄列示 2020 Mercedes-Maybach GLS 600 Nardo Grey，型號 PA-55307（LHD）。'),
('Para64','2020 Mercedes-Maybach GLS 600','PA-65307','PARA64 1:64','1:64','Nardo Grey RHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-mercedes','JADITOYS／PARA64 官方型錄列示 2020 Mercedes-Maybach GLS 600 Nardo Grey，型號 PA-55307（RHD）。'),
('Para64','2020 Mercedes-Maybach GLS 600','PA-55308','PARA64 1:64','1:64','Purple LHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-mercedes','JADITOYS／PARA64 官方型錄列示 2020 Mercedes-Maybach GLS 600 Purple，型號 PA-55308（LHD）。'),
('Para64','2020 Mercedes-Maybach GLS 600','PA-65308','PARA64 1:64','1:64','Purple RHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-mercedes','JADITOYS／PARA64 官方型錄列示 2020 Mercedes-Maybach GLS 600 Purple，型號 PA-55308（RHD）。'),
('Para64','2014 Toyota Land Cruiser LC76','PA-55311','PARA64 1:64','1:64','French Vanilla LHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-toyota','JADITOYS／PARA64 官方型錄列示 2014 Toyota Land Cruiser LC76 French Vanilla，型號 PA-55311（LHD）。'),
('Para64','2014 Toyota Land Cruiser LC76','PA-65311','PARA64 1:64','1:64','French Vanilla RHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-toyota','JADITOYS／PARA64 官方型錄列示 2014 Toyota Land Cruiser LC76 French Vanilla，型號 PA-55311（RHD）。'),
('Para64','2014 Toyota Land Cruiser LC76','PA-55312','PARA64 1:64','1:64','Silver Pearl LHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-toyota','JADITOYS／PARA64 官方型錄列示 2014 Toyota Land Cruiser LC76 Silver Pearl，型號 PA-55312（LHD）。'),
('Para64','2014 Toyota Land Cruiser LC76','PA-65312','PARA64 1:64','1:64','Silver Pearl RHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-toyota','JADITOYS／PARA64 官方型錄列示 2014 Toyota Land Cruiser LC76 Silver Pearl，型號 PA-55312（RHD）。'),
('Para64','2014 Toyota Land Cruiser LC76','PA-55313','PARA64 1:64','1:64','Merlot Red LHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-toyota','JADITOYS／PARA64 官方型錄列示 2014 Toyota Land Cruiser LC76 Merlot Red，型號 PA-55313（LHD）。'),
('Para64','2014 Toyota Land Cruiser LC76','PA-65313','PARA64 1:64','1:64','Merlot Red RHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-toyota','JADITOYS／PARA64 官方型錄列示 2014 Toyota Land Cruiser LC76 Merlot Red，型號 PA-55313（RHD）。'),
('Para64','2014 Toyota Land Cruiser LC76','PA-55314','PARA64 1:64','1:64','Vintage Gold LHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-toyota','JADITOYS／PARA64 官方型錄列示 2014 Toyota Land Cruiser LC76 Vintage Gold，型號 PA-55314（LHD）。'),
('Para64','2014 Toyota Land Cruiser LC76','PA-65314','PARA64 1:64','1:64','Vintage Gold RHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-toyota','JADITOYS／PARA64 官方型錄列示 2014 Toyota Land Cruiser LC76 Vintage Gold，型號 PA-55314（RHD）。'),
('Para64','2014 Toyota Land Cruiser LC76','PA-55315','PARA64 1:64','1:64','Graphite Grey LHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-toyota','JADITOYS／PARA64 官方型錄列示 2014 Toyota Land Cruiser LC76 Graphite Grey，型號 PA-55315（LHD）。'),
('Para64','2014 Toyota Land Cruiser LC76','PA-65315','PARA64 1:64','1:64','Graphite Grey RHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-toyota','JADITOYS／PARA64 官方型錄列示 2014 Toyota Land Cruiser LC76 Graphite Grey，型號 PA-55315（RHD）。'),
('Para64','2014 Toyota Land Cruiser LC76','PA-55316','PARA64 1:64','1:64','Sandy Taupe LHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-toyota','JADITOYS／PARA64 官方型錄列示 2014 Toyota Land Cruiser LC76 Sandy Taupe，型號 PA-55316（LHD）。'),
('Para64','2014 Toyota Land Cruiser LC76','PA-65316','PARA64 1:64','1:64','Sandy Taupe RHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-toyota','JADITOYS／PARA64 官方型錄列示 2014 Toyota Land Cruiser LC76 Sandy Taupe，型號 PA-55316（RHD）。'),
('Para64','2014 Toyota Land Cruiser LC76','PA-55318','PARA64 1:64','1:64','International Red Cross LHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-toyota','JADITOYS／PARA64 官方型錄列示 2014 Toyota Land Cruiser LC76 International Red Cross，型號 PA-55318（LHD）。'),
('Para64','2014 Toyota Land Cruiser LC76','PA-55319','PARA64 1:64','1:64','United Nations LHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-toyota','JADITOYS／PARA64 官方型錄列示 2014 Toyota Land Cruiser LC76 United Nations，型號 PA-55319（LHD）。')
) as v(brand,product_name,product_number,series,scale,color_version,source_name,source_url,notes)
where not exists (select 1 from public.dcg_model_catalog d where d.brand=v.brand and d.product_number=v.product_number);


-- Additional PARA64 Honda Civic variants verified in the JADITOYS official catalogue.
insert into public.dcg_model_catalog
(brand,product_name,product_number,series,scale,color_version,source_name,source_url,official_source_url,notes,status,image_url,image_license_status,image_license_note,image_checked_at)
select v.brand,v.product_name,v.product_number,v.series,v.scale,v.color_version,v.source_name,v.source_url,v.source_url,v.notes,'approved','',
'僅可連結官方來源','僅提供原廠型錄連結；未取得圖片重製、下載或熱連結授權。',now()
from (values
('Para64','2023 Honda Civic Type R (FL5)','PA-55581','PARA64 1:64','1:64','Championship White LHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 2023 Honda Civic Type R (FL5)，型號 PA-55581 LHD。'),
('Para64','2023 Honda Civic Type R (FL5)','PA-65581','PARA64 1:64','1:64','Championship White RHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 2023 Honda Civic Type R (FL5)，型號 PA-55581 RHD。'),
('Para64','2023 Honda Civic Type R (FL5)','PA-55582','PARA64 1:64','1:64','Rallye Red LHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 2023 Honda Civic Type R (FL5)，型號 PA-55582 LHD。'),
('Para64','2023 Honda Civic Type R (FL5)','PA-65582','PARA64 1:64','1:64','Rallye Red RHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 2023 Honda Civic Type R (FL5)，型號 PA-55582 RHD。'),
('Para64','2023 Honda Civic Type R (FL5)','PA-55583','PARA64 1:64','1:64','Boost Blue LHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 2023 Honda Civic Type R (FL5)，型號 PA-55583 LHD。'),
('Para64','2023 Honda Civic Type R (FL5)','PA-65583','PARA64 1:64','1:64','Boost Blue RHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 2023 Honda Civic Type R (FL5)，型號 PA-55583 RHD。'),
('Para64','2023 Honda Civic Type R (FL5)','PA-55584','PARA64 1:64','1:64','Sonic Grey LHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 2023 Honda Civic Type R (FL5)，型號 PA-55584 LHD。'),
('Para64','2023 Honda Civic Type R (FL5)','PA-65584','PARA64 1:64','1:64','Sonic Grey RHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 2023 Honda Civic Type R (FL5)，型號 PA-55584 RHD。'),
('Para64','2023 Honda Civic Type R (FL5)','PA-55586','PARA64 1:64','1:64','Indycar Pacecar','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 2023 Honda Civic Type R (FL5)，型號 PA-55586。'),
('Para64','2023 Honda Civic Type R (FL5)','PA-55587','PARA64 1:64','1:64','JACCS','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 2023 Honda Civic Type R (FL5)，型號 PA-55587。'),
('Para64','2023 Honda Civic Type R (FL5)','PA-55588','PARA64 1:64','1:64','Spoon','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 2023 Honda Civic Type R (FL5)，型號 PA-55588。'),
('Para64','1999 Honda Civic Si (EM1)','PA-55621','PARA64 1:64','1:64','Electron Blue with wing LHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 1999 Honda Civic Si (EM1)，型號 PA-55621 LHD。'),
('Para64','1999 Honda Civic Si (EM1)','PA-65621','PARA64 1:64','1:64','Electron Blue with wing RHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 1999 Honda Civic Si (EM1)，型號 PA-55621 RHD。'),
('Para64','1999 Honda Civic Si (EM1)','PA-55622','PARA64 1:64','1:64','Milano Red LHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 1999 Honda Civic Si (EM1)，型號 PA-55622 LHD。'),
('Para64','1999 Honda Civic Si (EM1)','PA-65622','PARA64 1:64','1:64','Milano Red RHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 1999 Honda Civic Si (EM1)，型號 PA-55622 RHD。'),
('Para64','1999 Honda Civic Si (EM1)','PA-55623','PARA64 1:64','1:64','Flamenco Black LHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 1999 Honda Civic Si (EM1)，型號 PA-55623 LHD。'),
('Para64','1999 Honda Civic Si (EM1)','PA-65623','PARA64 1:64','1:64','Flamenco Black RHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 1999 Honda Civic Si (EM1)，型號 PA-55623 RHD。'),
('Para64','1999 Honda Civic Si (EM1)','PA-55624','PARA64 1:64','1:64','Taffeta White LHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 1999 Honda Civic Si (EM1)，型號 PA-55624 LHD。'),
('Para64','1999 Honda Civic Si (EM1)','PA-65624','PARA64 1:64','1:64','Taffeta White RHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 1999 Honda Civic Si (EM1)，型號 PA-55624 RHD。'),
('Para64','1999 Honda Civic Si (EM1)','PA-55628','PARA64 1:64','1:64','Kanjo Livery','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 1999 Honda Civic Si (EM1)，型號 PA-55628。'),
('Para64','1995 Honda Civic Coupe (EJ1)','PA-55761','PARA64 1:64','1:64','Black LHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 1995 Honda Civic Coupe (EJ1)，型號 PA-55761 LHD。'),
('Para64','1995 Honda Civic Coupe (EJ1)','PA-65761','PARA64 1:64','1:64','Black RHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 1995 Honda Civic Coupe (EJ1)，型號 PA-55761 RHD。'),
('Para64','1995 Honda Civic Coupe (EJ1)','PA-55762','PARA64 1:64','1:64','Aztec Green LHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 1995 Honda Civic Coupe (EJ1)，型號 PA-55762 LHD。'),
('Para64','1995 Honda Civic Coupe (EJ1)','PA-65762','PARA64 1:64','1:64','Aztec Green RHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 1995 Honda Civic Coupe (EJ1)，型號 PA-55762 RHD。'),
('Para64','1995 Honda Civic Coupe (EJ1)','PA-55763','PARA64 1:64','1:64','Camellia Red LHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 1995 Honda Civic Coupe (EJ1)，型號 PA-55763 LHD。'),
('Para64','1995 Honda Civic Coupe (EJ1)','PA-65763','PARA64 1:64','1:64','Camellia Red RHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 1995 Honda Civic Coupe (EJ1)，型號 PA-55763 RHD。'),
('Para64','1995 Honda Civic Coupe (EJ1)','PA-55764','PARA64 1:64','1:64','Milano Red LHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 1995 Honda Civic Coupe (EJ1)，型號 PA-55764 LHD。'),
('Para64','1995 Honda Civic Coupe (EJ1)','PA-65764','PARA64 1:64','1:64','Milano Red RHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 1995 Honda Civic Coupe (EJ1)，型號 PA-55764 RHD。'),
('Para64','2007 Honda Civic Type R (FN2) Euro','PA-55391','PARA64 1:64','1:64','Milano Red LHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 2007 Honda Civic Type R (FN2) Euro，型號 PA-55391 LHD。'),
('Para64','2007 Honda Civic Type R (FN2) Euro','PA-65391','PARA64 1:64','1:64','Milano Red RHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 2007 Honda Civic Type R (FN2) Euro，型號 PA-55391 RHD。'),
('Para64','2007 Honda Civic Type R (FN2) Euro','PA-55392','PARA64 1:64','1:64','Championship White LHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 2007 Honda Civic Type R (FN2) Euro，型號 PA-55392 LHD。'),
('Para64','2007 Honda Civic Type R (FN2) Euro','PA-65392','PARA64 1:64','1:64','Championship White RHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 2007 Honda Civic Type R (FN2) Euro，型號 PA-55392 RHD。'),
('Para64','2007 Honda Civic Type R (FN2) Euro','PA-55393','PARA64 1:64','1:64','Nighthawk Black LHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 2007 Honda Civic Type R (FN2) Euro，型號 PA-55393 LHD。'),
('Para64','2007 Honda Civic Type R (FN2) Euro','PA-65393','PARA64 1:64','1:64','Nighthawk Black RHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 2007 Honda Civic Type R (FN2) Euro，型號 PA-55393 RHD。'),
('Para64','2007 Honda Civic Type R (FN2) Euro','PA-55394','PARA64 1:64','1:64','Alabaster Silver Metallic LHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 2007 Honda Civic Type R (FN2) Euro，型號 PA-55394 LHD。'),
('Para64','2007 Honda Civic Type R (FN2) Euro','PA-65394','PARA64 1:64','1:64','Alabaster Silver Metallic RHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 2007 Honda Civic Type R (FN2) Euro，型號 PA-55394 RHD。'),
('Para64','2007 Honda Civic Type R (FN2) Euro','PA-55395','PARA64 1:64','1:64','Sunlight Yellow LHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 2007 Honda Civic Type R (FN2) Euro，型號 PA-55395 LHD。'),
('Para64','2007 Honda Civic Type R (FN2) Euro','PA-65395','PARA64 1:64','1:64','Sunlight Yellow RHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 2007 Honda Civic Type R (FN2) Euro，型號 PA-55395 RHD。'),
('Para64','2007 Honda Civic Type R (FN2) Euro','PA-55396','PARA64 1:64','1:64','Sapphire Blue LHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 2007 Honda Civic Type R (FN2) Euro，型號 PA-55396 LHD。'),
('Para64','2007 Honda Civic Type R (FN2) Euro','PA-65396','PARA64 1:64','1:64','Sapphire Blue RHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 2007 Honda Civic Type R (FN2) Euro，型號 PA-55396 RHD。'),
('Para64','2007 Honda Civic Type R (FN2) Euro','PA-55397','PARA64 1:64','1:64','Racing Livery','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 2007 Honda Civic Type R (FN2) Euro，型號 PA-55397。'),
('Para64','2007 Honda Civic Type R (FN2) Euro','PA-55398','PARA64 1:64','1:64','White with Carbon Hood LHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 2007 Honda Civic Type R (FN2) Euro，型號 PA-55398 LHD。'),
('Para64','2007 Honda Civic Type R (FN2) Euro','PA-65398','PARA64 1:64','1:64','White with Carbon Hood RHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 2007 Honda Civic Type R (FN2) Euro，型號 PA-55398 RHD。'),
('Para64','2007 Honda Civic Type R (FN2) Euro','PA-65399','PARA64 1:64','1:64','Buddy Club','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 2007 Honda Civic Type R (FN2) Euro，型號 PA-65399。'),
('Para64','2007 Honda Civic Type R (FN2) Euro','PA-55400','PARA64 1:64','1:64','Red with Carbon Hood LHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 2007 Honda Civic Type R (FN2) Euro，型號 PA-55400 LHD。'),
('Para64','2007 Honda Civic Type R (FN2) Euro','PA-65400','PARA64 1:64','1:64','Red with Carbon Hood RHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 2007 Honda Civic Type R (FN2) Euro，型號 PA-55400 RHD。'),
('Para64','2001 Honda Civic Type R (EP3)','PA-55341','PARA64 1:64','1:64','Championship White LHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 2001 Honda Civic Type R (EP3)，型號 PA-55341 LHD。'),
('Para64','2001 Honda Civic Type R (EP3)','PA-65341','PARA64 1:64','1:64','Championship White RHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 2001 Honda Civic Type R (EP3)，型號 PA-55341 RHD。'),
('Para64','2001 Honda Civic Type R (EP3)','PA-55342','PARA64 1:64','1:64','Nighthawk Black LHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 2001 Honda Civic Type R (EP3)，型號 PA-55342 LHD。'),
('Para64','2001 Honda Civic Type R (EP3)','PA-65342','PARA64 1:64','1:64','Nighthawk Black RHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 2001 Honda Civic Type R (EP3)，型號 PA-55342 RHD。'),
('Para64','2001 Honda Civic Type R (EP3)','PA-55343','PARA64 1:64','1:64','Milano Red LHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 2001 Honda Civic Type R (EP3)，型號 PA-55343 LHD。'),
('Para64','2001 Honda Civic Type R (EP3)','PA-65343','PARA64 1:64','1:64','Milano Red RHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 2001 Honda Civic Type R (EP3)，型號 PA-55343 RHD。'),
('Para64','2001 Honda Civic Type R (EP3)','PA-55344','PARA64 1:64','1:64','Cosmic Grey LHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 2001 Honda Civic Type R (EP3)，型號 PA-55344 LHD。'),
('Para64','2001 Honda Civic Type R (EP3)','PA-65344','PARA64 1:64','1:64','Cosmic Grey RHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 2001 Honda Civic Type R (EP3)，型號 PA-55344 RHD。'),
('Para64','2001 Honda Civic Type R (EP3)','PA-55345','PARA64 1:64','1:64','Sunlight Yellow LHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 2001 Honda Civic Type R (EP3)，型號 PA-55345 LHD。'),
('Para64','2001 Honda Civic Type R (EP3)','PA-65345','PARA64 1:64','1:64','Sunlight Yellow RHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 2001 Honda Civic Type R (EP3)，型號 PA-55345 RHD。'),
('Para64','2001 Honda Civic Type R (EP3)','PA-55346','PARA64 1:64','1:64','Vivid Blue Pearl LHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 2001 Honda Civic Type R (EP3)，型號 PA-55346 LHD。'),
('Para64','2001 Honda Civic Type R (EP3)','PA-65346','PARA64 1:64','1:64','Vivid Blue Pearl RHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 2001 Honda Civic Type R (EP3)，型號 PA-55346 RHD。'),
('Para64','2001 Honda Civic Type R (EP3)','PA-55347','PARA64 1:64','1:64','White with Carbon Parts LHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 2001 Honda Civic Type R (EP3)，型號 PA-55347 LHD。'),
('Para64','2001 Honda Civic Type R (EP3)','PA-65347','PARA64 1:64','1:64','White with Carbon Parts RHD','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 2001 Honda Civic Type R (EP3)，型號 PA-55347 RHD。'),
('Para64','2001 Honda Civic Type R (EP3)','PA-55348','PARA64 1:64','1:64','Spoon','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 2001 Honda Civic Type R (EP3)，型號 PA-55348。'),
('Para64','2001 Honda Civic Type R (EP3)','PA-65349','PARA64 1:64','1:64','BTCC Honda Racing','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 2001 Honda Civic Type R (EP3)，型號 PA-65349。'),
('Para64','2001 Honda Civic Type R (EP3)','PA-66351','PARA64 1:64','1:64','Silk Cut','JADITOYS / PARA64 官方型錄','https://jadi-modelcraft.com/1%3A64-honda','官方型錄列示 2001 Honda Civic Type R (EP3)，型號 PA-66351。')
) as v(brand,product_name,product_number,series,scale,color_version,source_name,source_url,notes)
where not exists(select 1 from public.dcg_model_catalog d where d.brand=v.brand and d.product_number=v.product_number);


-- Normalize the right-hand-drive Honda SKU values and their descriptive notes.
update public.dcg_model_catalog
set product_number='PA-6'||substr(product_number,5),
    notes=regexp_replace(notes,'PA-55([0-9]{3}) RHD','PA-65\\1 RHD','g'),
    updated_at=now()
where brand='Para64' and product_number like '65-55%';
update public.dcg_model_catalog
set notes=regexp_replace(notes,'PA-55([0-9]{3}) RHD','PA-65\\1 RHD','g'),
    updated_at=now()
where brand='Para64' and color_version like '%RHD'
  and product_number like 'PA-65%'
  and notes ~ 'PA-55[0-9]{3} RHD';
