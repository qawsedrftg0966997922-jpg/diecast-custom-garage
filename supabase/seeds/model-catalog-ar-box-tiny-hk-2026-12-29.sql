-- Verified AR Box additions from Tiny Hong Kong catalog (checked 2026-12-29).
-- Retailer catalog source; no local Taiwan prices inferred.
insert into public.dcg_model_catalog
(brand,product_name,product_number,series,scale,source_name,source_url,notes,status)
select v.brand,v.product_name,v.product_number,v.series,v.scale,v.source_name,v.source_url,v.notes,v.status
from (values
 ('AR Box','Land Rover Defender 110 Heritage Edition 2015 Green','610304001','AR Box 1:64','1:64','Tiny Hong Kong 商品型錄','https://www.tiny.com.hk/locale/en-US/categoryofcorp.aspx?corpname=tiny&tag=951','零售商型錄列示產品編號與配色；未將零售價格當作台灣售價。','approved'),
 ('AR Box','RUF SCR 2018 (911 SC) 2025 CTE Edition Irish Green','680201021','AR Box x Tenmil','1:64','Tiny Hong Kong 商品型錄','https://www.tiny.com.hk/locale/en-US/categoryofcorp.aspx?corpname=tiny&tag=951','零售商型錄列示 AR Box x Tenmil、產品編號與配色。','approved'),
 ('AR Box','Land Rover Defender 110 Camel Trophy Support Unit Borneo 2026 Beijing HEC Presentation','610315101','AR Box 1:64','1:64','Tiny Hong Kong 商品型錄','https://www.tiny.com.hk/locale/en-US/categoryofcorp.aspx?corpname=tiny&tag=951','零售商型錄列示產品編號與版本名稱。','approved'),
 ('AR Box','BMW M3 E30 Black','630101011','AR Box 1:64','1:64','Tiny Hong Kong 商品型錄','https://www.tiny.com.hk/locale/en-US/categoryofcorp.aspx?corpname=tiny&tag=951','零售商型錄列示產品編號與車色。','approved'),
 ('AR Box','BMW Isetta Fire Engine Set Red','630302001','AR Box 1:64','1:64','Tiny Hong Kong 商品型錄','https://www.tiny.com.hk/locale/en-US/categoryofcorp.aspx?corpname=tiny&tag=951','零售商型錄列示套裝產品編號與車色。','approved'),
 ('AR Box','BMW Isetta with Ski & Trailer Set Orange','630301001','AR Box 1:64','1:64','Tiny Hong Kong 商品型錄','https://www.tiny.com.hk/locale/en-US/categoryofcorp.aspx?corpname=tiny&tag=951','零售商型錄列示套裝產品編號與車色。','approved'),
 ('AR Box','Porsche 992 GT3 R 2026 GT World Challenge Asia Sepang #911','640004001','AR Box 1:64','1:64','Tiny Hong Kong 商品型錄','https://www.tiny.com.hk/locale/en-US/categoryofcorp.aspx?corpname=tiny&tag=951','零售商型錄列示產品編號與賽事塗裝。','approved')
) as v(brand,product_name,product_number,series,scale,source_name,source_url,notes,status)
where not exists (select 1 from public.dcg_model_catalog d where d.product_number=v.product_number)
returning brand,product_name,product_number;
