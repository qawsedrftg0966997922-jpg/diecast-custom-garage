-- Replace broad MINI GT category-list sources with official exact-item-number searches.
-- This is a fallback only where a direct product-detail URL has not been verified.
update public.dcg_model_catalog
set source_url='https://minigt.tsm-models.com/index.php?action=product-search&keywords=' || replace(product_number,' ','%20'),
    source_name='MINI GT 官方型號搜尋',
    updated_at=now()
where brand='Mini GT'
  and source_url like '%action=product-list%'
  and product_number is not null
  and btrim(product_number)<>'';