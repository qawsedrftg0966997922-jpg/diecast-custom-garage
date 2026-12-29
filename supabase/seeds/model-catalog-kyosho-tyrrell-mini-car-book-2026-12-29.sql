-- DCG Kyosho official 1:64 additions: MINI CAR & BOOK and Tyrrell series
-- Product numbers and scale verified from Kyosho official product pages.
insert into public.dcg_model_catalog
(brand, product_name, product_number, series, scale, release_date, color_version, source_name, source_url, notes, status)
select v.brand, v.product_name, v.product_number, v.series, v.scale, v.release_date, v.color_version, v.source_name, v.source_url, v.notes, 'approved'
from (values
('Kyosho','Nissan Fairlady Z Customized Edition','K07120P','MINI CAR & BOOK','1:64',null,'Customized Edition','Kyosho Official Product Page','https://dc.kyosho.com/ja/k07120p.html','京商官方商品頁明確標示1/64車模，附實車與模型解說書。'),
('Kyosho','Tyrrell P34 No.3 1977','K07038B3','Tyrrell Series','1:64','2025-03-01'::date,'No.3','Kyosho Official Product Page','https://dc.kyosho.com/ja/k07038b3.html','京商官方商品頁確認1/64、1977 Tyrrell P34 No.3及2025年3月發售。'),
('Kyosho','Tyrrell P34 No.4 1977','K07038B4','Tyrrell Series','1:64','2025-03-01'::date,'No.4','Kyosho Official Product Page','https://dc.kyosho.com/ja/k07038b4.html','京商官方商品頁確認1/64、1977 Tyrrell P34 No.4及2025年3月發售。'),
('Kyosho','Tyrrell P34/2 No.3 1977','K07038B5','Tyrrell Series','1:64','2025-03-01'::date,'No.3','Kyosho Official Product Page','https://dc.kyosho.com/ja/k07038b5.html','京商官方商品頁確認1/64、1977 Tyrrell P34/2 No.3及2025年3月發售。'),
('Kyosho','Tyrrell P34/2 No.4 1977','K07038B6','Tyrrell Series','1:64',null,'No.4','Kyosho Official Product Page','https://dc.kyosho.com/ja/product/k07038b6.html','京商官方商品頁系列關聯商品明確列示1/64 Tyrrell P34/2 No.4 1977。')
) as v(brand,product_name,product_number,series,scale,release_date,color_version,source_name,source_url,notes)
where not exists (
  select 1 from public.dcg_model_catalog c
  where upper(trim(c.product_number)) = upper(trim(v.product_number))
);
