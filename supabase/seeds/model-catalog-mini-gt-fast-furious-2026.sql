-- Add two missing Fast & Furious releases verified against MINI GT official product pages on 2026-12-29.
insert into public.dcg_model_catalog
(brand,product_name,product_number,series,scale,color_version,source_name,source_url,notes,status,image_url)
select v.brand,v.product_name,v.product_number,v.series,v.scale,v.color_version,v.source_name,v.source_url,v.notes,v.status,v.image_url
from (values
('Mini GT','Honda S2000 VeilSide Millenium "The Fast and the Furious" Johnny Tran','MGT01253','Fast & Furious','1:64','VeilSide Millenium','MINI GT 官方產品頁','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2480','官方產品頁標示 1:64、Pre-Order；核對日期 2026-12-29。','approved',''),
('Mini GT','Dodge Charger "Fast & Furious" Dominic Toretto','MGT01255','Fast & Furious','1:64','Dominic Toretto edition','MINI GT 官方產品頁','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2481','官方產品頁標示 1:64、Pre-Order；核對日期 2026-12-29。','approved','')
) as v(brand,product_name,product_number,series,scale,color_version,source_name,source_url,notes,status,image_url)
where not exists(select 1 from public.dcg_model_catalog c where upper(c.product_number)=upper(v.product_number));
