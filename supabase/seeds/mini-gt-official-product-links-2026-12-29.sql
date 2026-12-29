-- Exact MINI GT official product detail URLs verified by following each item from the official paginated catalog on 2026-12-29.
update public.dcg_model_catalog as c
set source_url=v.source_url,updated_at=now()
from (values
('MGT01441','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2461'),
('MGT01442','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2462'),
('MGT01443','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2474'),
('MGT01444','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2475'),
('MGT01445','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2476'),
('MGT01446','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2477'),
('MGT01447','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2478'),
('MGT01453','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2494'),
('MGT01454','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2495'),
('MGT01455','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2496'),
('MGT01456','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2497'),
('MGT01457','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2498'),
('MGT01458','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2499'),
('MGT01459','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2506'),
('MGT01460','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2507'),
('MGT01461','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2508'),
('MGT01462','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2509'),
('MGT01463','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2510'),
('MGT01464','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2511'),
('MGT01465','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2491'),
('MGT01466','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2492'),
('MGT01467','https://minigt.tsm-models.com/index.php?action=product-detail&b_id=13&id=2493')
) as v(product_number,source_url)
where upper(c.product_number)=upper(v.product_number);
