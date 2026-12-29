-- Verified against Takara Tomy official December 2026 Tomica release page.
-- Unknown scales are deliberately recorded as "未標示（官方頁未提供）" rather than assumed to be 1:64.
insert into public.dcg_model_catalog
(brand,product_name,product_number,series,scale,source_name,source_url,notes,status,image_url)
select v.brand,v.product_name,v.product_number,v.series,v.scale,v.source_name,v.source_url,v.notes,v.status,v.image_url
from (values
('Tomica','Honda Super Cub & Sidecar Food Stall','No.135','Tomica Regular','未標示（官方頁未提供）','TOMY 官方 2026年12月新產品頁','https://www.takaratomy.co.jp/products/tomica/new/2612.htm','2026年12月預定；官方資料描述屋台可連結／拆卸，調理台可替換。','approved',''),
('Tomica','SPOON CIVIC FL5','BL26','tomica custom works','未標示（官方頁未提供）','TOMY 官方 2026年12月新產品頁','https://www.takaratomy.co.jp/products/tomica/new/2612.htm','2026年12月預定；官方列出可換輪圈、調整車高、更換後擾流翼及開啟引擎蓋。','approved',''),
('Tomica','SPOON CIVIC FL5 (Demo Car)','WH26','tomica custom works','未標示（官方頁未提供）','TOMY 官方 2026年12月新產品頁','https://www.takaratomy.co.jp/products/tomica/new/2612.htm','2026年12月預定；官方列出可換輪圈、調整車高、更換後擾流翼及開啟引擎蓋。','approved',''),
('Tomica','NISSAN FAIRLADY Z','GN26','tomica custom works','未標示（官方頁未提供）','TOMY 官方 2026年12月新產品頁','https://www.takaratomy.co.jp/products/tomica/new/2612.htm','2026年12月預定；官方列出可換輪圈、調整車高及開啟引擎蓋。','approved',''),
('Tomica','NISSAN FAIRLADY Z','OR26','tomica custom works','未標示（官方頁未提供）','TOMY 官方 2026年12月新產品頁','https://www.takaratomy.co.jp/products/tomica/new/2612.htm','2026年12月預定；官方列出可換輪圈、調整車高及開啟引擎蓋。','approved','')
) as v(brand,product_name,product_number,series,scale,source_name,source_url,notes,status,image_url)
where not exists(
 select 1 from public.dcg_model_catalog c
 where c.brand=v.brand and upper(c.product_number)=upper(v.product_number)
);
update public.dcg_model_catalog
set product_name='Mazda RX-8',
    scale='1:59',
    source_name='TOMY 官方 2026年12月新產品頁',
    source_url='https://www.takaratomy.co.jp/products/tomica/new/2612.htm',
    notes='2026年12月預定；Tomica Premium No.35，官方標示比例 1/59，左右車門可開啟。',
    updated_at=now()
where brand='Tomica' and product_number='Premium No.35';
update public.dcg_model_catalog
set source_name='TOMY 官方 2026年12月新產品頁',
    source_url='https://www.takaratomy.co.jp/products/tomica/new/2612.htm',
    updated_at=now()
where brand='Tomica' and product_number in ('No.58 (2026 Current Lineup)','No.88 (2026 Current Lineup)');
