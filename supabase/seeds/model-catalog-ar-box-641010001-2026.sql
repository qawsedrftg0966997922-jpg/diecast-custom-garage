-- DCG AR Box verified product addition
-- Source checked: 2026-12-29
-- Item 641010001 was announced on 2026-12-07. Price and ship date were not announced.
insert into public.dcg_model_catalog
(brand,product_name,product_number,series,scale,source_name,source_url,notes,status)
select
 'AR Box',
 'Porsche 911 GT2 RS (991.2) GT Silver',
 '641010001',
 'AR Box No. 98',
 '1:64',
 'Syntax Diecast（品牌發表消息整理）',
 'https://syntaxdiecast.com/news/almost-real-announces-arbox-1-64-porsche-911-gt2-rs-in-gt-silver/',
 '2026-12-07 發表消息列出型號 641010001、991.2 GT2 RS、GT Silver；未公布售價與出貨日期，故不填價格或上市日期。',
 'approved'
where not exists (
 select 1 from public.dcg_model_catalog where product_number='641010001'
);
