-- Source links for MINI GT entries. Uses the official product-search endpoint by exact item number.
-- Search links are used where a stable individual product-detail URL has not been independently verified.
update public.dcg_model_catalog as c
set source_url=v.source_url, updated_at=now()
from (values
('MGT01467','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGT01467'),
('MGT01466','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGT01466'),
('MGT01465','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGT01465'),
('MGT01464','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGT01464'),
('MGT01463','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGT01463'),
('MGT01462','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGT01462'),
('MGT01461','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGT01461'),
('MGT01460','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGT01460'),
('MGT01459','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGT01459'),
('MGT01458','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGT01458'),
('MGT01458L','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGT01458L'),
('MGT01457','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGT01457'),
('MGT01457L','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGT01457L'),
('MGT01456','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGT01456'),
('MGT01456L','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGT01456L'),
('MGT01455','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGT01455'),
('MGT01454','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGT01454'),
('MGT01454L','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGT01454L'),
('MGT01453','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGT01453'),
('MGT01453L','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGT01453L'),
('MGT01447','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGT01447'),
('MGT01446','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGT01446'),
('MGT01445','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGT01445'),
('MGT01444','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGT01444'),
('MGT01443','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGT01443'),
('MGT01442','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGT01442'),
('MGT01441','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGT01441'),
('MGT01440','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGT01440'),
('MGT01439','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGT01439'),
('MGT01435','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGT01435'),
('MGT01429','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGT01429'),
('MGT01424','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGT01424'),
('MGT01423','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGT01423'),
('MGT01422','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGT01422'),
('MGT01359','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGT01359'),
('MGT01349','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGT01349'),
('MGT01188','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGT01188'),
('MGTS0025','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGTS0025'),
('MGTS0026','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGTS0026'),
('MGTS0027','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGTS0027'),
('MGTS0028','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGTS0028'),
('MGT01387-R','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGT01387-R'),
('MGT01388-R','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGT01388-R')
) as v(product_number,source_url)
where upper(c.product_number)=upper(v.product_number)
  and c.source_url is distinct from v.source_url
returning c.product_number,c.source_url;
