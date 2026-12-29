-- Verified 7-ELEVEN Taiwan x Tarmac Works 1:64 limited collaboration series.
-- Official campaign page: https://www.7-11.com.tw/upload3/ePoint/487/tarmac_event.pdf
-- The official source lists five limited models, but does not publish a per-model production quantity or Tarmac SKU.
insert into public.dcg_model_catalog
(brand,product_name,product_number,series,scale,release_date,color_version,source_name,source_url,image_url,notes,status,collaboration_partner,edition_type,limited_quantity,release_channel)
select v.brand,v.product_name,null,v.series,'1:64',null,v.color_version,'7-ELEVEN Taiwan 官方活動公告','https://www.7-11.com.tw/upload3/ePoint/487/tarmac_event.pdf','',v.notes,'approved','7-ELEVEN','聯名限量',null,'台灣 7-ELEVEN 獨家；小7集點卡 6 點加價購'
from (values
('Tarmac Works','Porsche 911 GT3 R 24h of Le Mans 2025 – Powering Your Dreams（7-ELEVEN 台灣限定版）','Tarmac Works × 7-ELEVEN 2027 台灣限定','白底粉紅塗裝；Iron Dames 女性車手主題','2025 利曼 24 小時耐力賽參戰塗裝；7-ELEVEN 官方列為五款限量系列之一，活動期間 2027-01-01 至 2027-02-23；官方未公開單款生產數量。'),
('Tarmac Works','Porsche 911 GT3 R 24h of SPA 2025 – Blue Bauhinia（7-ELEVEN 台灣限定版）','Tarmac Works × 7-ELEVEN 2027 台灣限定','藍色塗裝；洋紫荊花紋','2025 斯帕 24 小時耐力賽塗裝；7-ELEVEN 官方列為五款限量系列之一，活動期間 2027-01-01 至 2027-02-23；官方未公開單款生產數量。'),
('Tarmac Works','Porsche 911 GT3 R 24h of SPA 2025 – Green / Yellow（7-ELEVEN 台灣限定版）','Tarmac Works × 7-ELEVEN 2027 台灣限定','深綠車身；黃色拉花','2025 斯帕 24 小時耐力賽塗裝；7-ELEVEN 官方列為五款限量系列之一，活動期間 2027-01-01 至 2027-02-23；官方未公開單款生產數量。'),
('Tarmac Works','RWB 997 White（7-ELEVEN 台灣限定版）','Tarmac Works × 7-ELEVEN 2027 台灣限定','白色塗裝；黑色拉花；Champion wing 尾翼','RWB 997 Coupe；7-ELEVEN 官方列為五款限量系列之一，活動期間 2027-01-01 至 2027-02-23；官方未公開單款生產數量。'),
('Tarmac Works','RWB 964 Pink（7-ELEVEN 台灣限定版）','Tarmac Works × 7-ELEVEN 2027 台灣限定','星光寶石紅塗裝；加高尾翼','RWB 964 Coupe；7-ELEVEN 官方列為五款限量系列之一，活動期間 2027-01-01 至 2027-02-23；官方未公開單款生產數量。')
) as v(brand,product_name,series,color_version,notes)
where not exists (select 1 from public.dcg_model_catalog x where x.brand=v.brand and lower(x.product_name)=lower(v.product_name));
