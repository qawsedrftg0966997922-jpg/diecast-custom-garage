-- Reproducible source-link refresh for MINI GT official catalog entries.
-- Direct item detail URLs verified against MINI GT's official website on 2026-12-29.
update public.dcg_model_catalog as c
set source_url=v.source_url, updated_at=now()
from (values
('MGT01467','https://minigt.tsm-models.com/index.php?action=product-detail&id=2493'),
('MGT01466','https://minigt.tsm-models.com/index.php?action=product-detail&id=2492'),
('MGT01465','https://minigt.tsm-models.com/index.php?action=product-detail&id=2491'),
('MGT01464','https://minigt.tsm-models.com/index.php?action=product-detail&id=2511'),
('MGT01463','https://minigt.tsm-models.com/index.php?action=product-detail&id=2510'),
('MGT01462','https://minigt.tsm-models.com/index.php?action=product-detail&id=2509'),
('MGT01461','https://minigt.tsm-models.com/index.php?action=product-detail&id=2508'),
('MGT01460','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2507'),
('MGT01459','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2506'),
('MGT01458','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2499'),
('MGT01458L','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2499'),
('MGT01457','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2498'),
('MGT01457L','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2498'),
('MGT01456','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2497'),
('MGT01456L','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2497'),
('MGT01455','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2496'),
('MGT01454','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2495'),
('MGT01454L','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2495'),
('MGT01453','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2494'),
('MGT01453L','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2494'),
('MGT01447','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2478'),
('MGT01446','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2477'),
('MGT01445','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2476'),
('MGT01444','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2475'),
('MGT01443','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2474'),
('MGT01442','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2462'),
('MGT01441','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2461'),
('MGT01440','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2460'),
('MGT01439','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2459'),
('MGT01435','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2442'),
('MGT01429','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=10&id=2435'),
('MGT01424','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2441'),
('MGT01423','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2473'),
('MGT01422','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2440'),
('MGT01359','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2468'),
('MGT01349','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2467'),
('MGT01188','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2457'),
('MGTS0025','https://minigt.tsm-models.com/index.php?action=product-detail&id=2479'),
('MGTS0026','https://minigt.tsm-models.com/index.php?action=product-detail&id=2191'),
('MGTS0027','https://minigt.tsm-models.com/index.php?action=product-detail&id=2443'),
('MGTS0028','https://minigt.tsm-models.com/index.php?action=product-detail&id=2444'),
('MGT01387-R','https://minigt.tsm-models.com/index.php?action=product-detail&id=2479'),
('MGT01388-R','https://minigt.tsm-models.com/index.php?action=product-detail&id=2479')
) as v(product_number,source_url)
where upper(c.product_number)=upper(v.product_number)
  and c.source_url is distinct from v.source_url
returning c.product_number,c.source_url;
