-- Curated MINI GT boxed-set variants, verified against official product pages on 2026-12-29.
-- These are component model numbers listed inside official sets; standalone retail availability is not implied.
insert into public.dcg_model_catalog
 (brand,product_name,product_number,series,scale,color_version,source_name,source_url,notes,status,image_url)
select v.brand,v.product_name,v.product_number,v.series,'1:64',v.color_version,
       'MINI GT 官方網站',v.source_url,v.notes,'approved',''
from (values
 ('Lamborghini','Lamborghini Huracán Sterrato All-Terrain NEVE LHD','MGT01232-L','MGTS0026 All-Terrain Set','NEVE','https://minigt.tsm-models.com/index.php?action=product-detail&id=2191','官方 MGTS0026 套裝內容；單款是否獨立販售未確認。'),
 ('Lamborghini','Lamborghini Huracán Sterrato All-Terrain SABBIA LHD','MGT01233-L','MGTS0026 All-Terrain Set','SABBIA','https://minigt.tsm-models.com/index.php?action=product-detail&id=2191','官方 MGTS0026 套裝內容；單款是否獨立販售未確認。'),
 ('Lamborghini','Lamborghini Huracán Sterrato All-Terrain BOSCO LHD','MGT01234-L','MGTS0026 All-Terrain Set','BOSCO','https://minigt.tsm-models.com/index.php?action=product-detail&id=2191','官方 MGTS0026 套裝內容；單款是否獨立販售未確認。'),
 ('Lamborghini','Lamborghini Huracán Sterrato All-Terrain TERRA LHD','MGT01235-L','MGTS0026 All-Terrain Set','TERRA','https://minigt.tsm-models.com/index.php?action=product-detail&id=2191','官方 MGTS0026 套裝內容；單款是否獨立販售未確認。'),
 ('Nissan','Nissan Skyline GT-R (R32) LB-Kaido Works Yellow #23 RHD','MGT01320-R2','MGTS0027 INOZETEK x Liberty Walk R32 Set 2026 Show Edition','Yellow #23','https://minigt.tsm-models.com/index.php?action=product-detail&id=2443','官方 MGTS0027 套裝內容；套裝限定版本。'),
 ('Nissan','Nissan Skyline GT-R (R32) LB-Kaido Works Black #23 RHD','MGT01321-R2','MGTS0027 INOZETEK x Liberty Walk R32 Set 2026 Show Edition','Black #23','https://minigt.tsm-models.com/index.php?action=product-detail&id=2443','官方 MGTS0027 套裝內容；套裝限定版本。'),
 ('Nissan','Nissan Skyline GT-R (R32) LB-Kaido Works Liqui Moly #13 RHD','MGT01322-R2','MGTS0027 INOZETEK x Liberty Walk R32 Set 2026 Show Edition','Liqui Moly #13','https://minigt.tsm-models.com/index.php?action=product-detail&id=2443','官方 MGTS0027 套裝內容；套裝限定版本。'),
 ('Abarth','Abarth 595 LB-WORKS TBC LHD','MGT01354-L2','MGTS0028 INOZETEK x TBC Set 2026 Show Edition','TBC','https://minigt.tsm-models.com/index.php?action=product-detail&id=2444','官方 MGTS0028 套裝內容；套裝限定版本。'),
 ('Toyota','Toyota GR Supra LB★WORKS TBC LHD','MGT01355-L2','MGTS0028 INOZETEK x TBC Set 2026 Show Edition','TBC','https://minigt.tsm-models.com/index.php?action=product-detail&id=2444','官方 MGTS0028 套裝內容；套裝限定版本。'),
 ('Nissan','Nissan 180SX LB-Super Silhouette TBC RHD','MGT01356-R2','MGTS0028 INOZETEK x TBC Set 2026 Show Edition','TBC','https://minigt.tsm-models.com/index.php?action=product-detail&id=2444','官方 MGTS0028 套裝內容；套裝限定版本。')
) as v(brand,product_name,product_number,series,color_version,source_url,notes)
where not exists (
 select 1 from public.dcg_model_catalog c
 where upper(c.product_number)=upper(v.product_number)
);
