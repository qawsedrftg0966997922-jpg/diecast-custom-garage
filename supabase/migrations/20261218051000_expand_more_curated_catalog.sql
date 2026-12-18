-- Expand curated catalog: TLV, Hobby Japan, AR Box and Bburago.
-- Source URLs are product/brand references; records are marked approved only as sourced records,
-- not as manufacturer-certified completeness.
insert into public.dcg_model_catalog
(brand,product_name,product_number,series,scale,release_date,color_version,source_name,source_url,notes,submitted_by,status)
select v.brand,v.product_name,v.product_number,v.series,v.scale,v.release_date,v.color_version,v.source_name,v.source_url,v.notes,null,'approved'
from (values
('Tomica Limited Vintage','Toyota Toyopet Crown','TLV-147a','Tomica Limited Vintage','1:64',date '2014-12-01','Black','MILESTONE 產品資料','https://b2b.mile-stone.jp/en/products/groups/18091','來源頁列明 1/64 與 TLV-147a 型號。'),
('Tomica Limited Vintage','Toyota Toyopet Crown','TLV-147b','Tomica Limited Vintage','1:64',date '2014-12-01','Gray','MILESTONE 產品資料','https://b2b.mile-stone.jp/en/products/groups/18091','來源頁列明 1/64 與 TLV-147b 型號。'),
('Tomica Limited Vintage','Toyota Crown Deluxe','TLV-148a','Tomica Limited Vintage','1:64',date '2015-01-01','Blue','MILESTONE 產品資料','https://b2b.mile-stone.jp/en/products/groups/18091','來源頁列明 1/64 與 TLV-148a 型號。'),
('Tomica Limited Vintage','Toyota Crown Deluxe','TLV-148b','Tomica Limited Vintage','1:64',date '2015-01-01','Green','MILESTONE 產品資料','https://b2b.mile-stone.jp/en/products/groups/18091','來源頁列明 1/64 與 TLV-148b 型號。'),
('Hobby Japan','Honda Prelude XX AB Early Type','HJ641086ABL','HJ64','1:64',date '2026-04-15','Blue Metallic','HobbySearch 1999.co.jp','https://www.1999.co.jp/eng/11253490','商品頁列明 1/64、Hobby Japan、產品編號。'),
('Hobby Japan','Honda Prelude XX AB Early Type','HJ641086AS','HJ64','1:64',date '2026-04-15','Silver Metallic','HobbySearch 1999.co.jp','https://www.1999.co.jp/eng/11253491','商品頁列明 1/64、Hobby Japan、產品編號。'),
('Hobby Japan','Honda Prelude XX AB Early Type','HJ641086AR','HJ64','1:64',date '2026-04-15','Red','HobbySearch 1999.co.jp','https://www.1999.co.jp/eng/11253493','商品頁列明 1/64、Hobby Japan、產品編號。'),
('Hobby Japan','Toyota Land Cruiser 250 ZX First Edition RHD','HJ641081ABE','HJ64','1:64',date '2026-05-25','Sand','HobbySearch 1999.co.jp','https://www.1999.co.jp/eng/11265751','商品頁列明 1/64、Hobby Japan、產品編號。'),
('AR Box','Land Rover Defender 110 & 90 2020','610000-009','AR Box','1:64',date '2021-01-21',null,'Almost Real 官方網站','https://www.armodel.com.cn/news/detail.html?id=36','官方品牌新聞列明款號與 1/64 比例。'),
('AR Box','Porsche 911 (F-Model)','AR641001001','AR Box','1:64',null,'Enamel Blue','Metro Hobbies','https://www.metrohobbies.com.au/products/almost-real-ar-box-porsche-911-enamel-blue','零售產品頁列明 AR Box、1:64 與產品編號。'),
('AR Box','Porsche 992 GT3 R 2026 GT World Challenge Asia','640009001','AR Box','1:64',null,'Red / White Okayama 911','She Love Cars','https://she-love-cars.shoprocket.io/products/ar-box-almost-real-1-64-diecast-model-porsche-licensed-products-992-gt3-r-2026-2026-gt-world-challenge-asia-racing-car-series-red-white-okayama-911-640009001','零售產品頁列明 AR Box、1:64 與產品編號；發售時間為預訂資訊，未當作實際上市日期。'),
('Bburago','Audi R8','18-59001','Bburago 1:64','1:64',null,'Flat Black / Red','Bburago 2016 型錄（經銷商 PDF）','https://midex.pl/wp-content/uploads/2016/02/2016-Bburago.pdf','型錄第 63 頁列出 1/64 車款與編號。'),
('Bburago','BMW 645 Ci Cabrio','18-59002','Bburago 1:64','1:64',null,'Gold','Bburago 2016 型錄（經銷商 PDF）','https://midex.pl/wp-content/uploads/2016/02/2016-Bburago.pdf','型錄第 63 頁列出 1/64 車款與編號。'),
('Bburago','BMW 760 Li','18-59003','Bburago 1:64','1:64',null,'White / Black','Bburago 2016 型錄（經銷商 PDF）','https://midex.pl/wp-content/uploads/2016/02/2016-Bburago.pdf','型錄第 63 頁列出 1/64 車款與編號。'),
('Bburago','Bugatti Veyron 16.4 Grand Sport Vitesse','18-59045','Bburago 1:64','1:64',null,'Orange','Bburago 2016 型錄（經銷商 PDF）','https://midex.pl/wp-content/uploads/2016/02/2016-Bburago.pdf','型錄第 63 頁列出 1/64 車款與編號。')
) as v(brand,product_name,product_number,series,scale,release_date,color_version,source_name,source_url,notes)
where not exists (
 select 1 from public.dcg_model_catalog c
 where c.brand=v.brand and lower(coalesce(c.product_number,''))=lower(coalesce(v.product_number,''))
);
