-- DCG Kyosho official 1:64 product additions
-- Sources: Kyosho official product pages. No prices imported; prices are Japan-market listings.
insert into public.dcg_model_catalog
(brand, product_name, product_number, series, scale, release_date, color_version, source_name, source_url, notes, status)
select v.brand, v.product_name, v.product_number, v.series, v.scale, v.release_date, v.color_version, v.source_name, v.source_url, v.notes, 'approved'
from (values
('Kyosho','Nissan Skyline GT-R R34 MOONEYES Candy Lime Gold MOTN LED (1)','K07134LM1','MOTN','1:64','2026-09-01'::date,'Candy Lime Gold','Kyosho Official Product Page','https://dc.kyosho.com/ja/k07134lm1.html','京商官方商品頁確認型號、1:64、LED MOTN規格與2026年9月發售。'),
('Kyosho','KYOSHO MINI CAR & BOOK No.23 Subaru WRX NBR Challenge 2023 Online Edition','K07129N23L','MINI CAR & BOOK / MOTN','1:64',null,'Online Edition / Blue base','Kyosho Official Product Page','https://dc.kyosho.com/ja/k07129n23l.html','官方線上限定套裝，含1:64車模、MOTN LED底座與限定寫真冊；800套限定。'),
('Kyosho','KYOSHO MINI CAR & BOOK No.25 HKS Skyline GT-R Gr.A 1993','K07012LA','MINI CAR & BOOK / MOTN','1:64',null,'HKS livery','Kyosho Official Product Page','https://dc.kyosho.com/ja/k07012la.html','京商官方商品頁確認1:64 HKS Skyline GT-R Gr.A 1993，車內已配置燈組，需另購MOTN底座點燈。'),
('Kyosho','Nismo R35 GT-R GT3 Test Car MOTN LED Matte Black','K07131LBK','MOTN','1:64','2025-10-01'::date,'Matte Black','Kyosho Official Product Page','https://dc.kyosho.com/ja/k07131lbk.html','京商官方商品頁確認型號、霧黑配色、1:64及2025年10月發售。')
) as v(brand,product_name,product_number,series,scale,release_date,color_version,source_name,source_url,notes)
where not exists (
  select 1 from public.dcg_model_catalog c
  where upper(trim(c.product_number)) = upper(trim(v.product_number))
);
