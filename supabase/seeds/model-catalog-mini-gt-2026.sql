insert into public.dcg_model_catalog
  (brand, product_name, product_number, series, scale, color_version, source_name, source_url, notes, status)
select 'Mini GT', v.product_name, v.product_number, v.series, v.scale, v.color_version, v.source_name, v.source_url, v.notes, v.status
from (values
('Nissan LB-Super Silhouette (S15) SILVIA Red - Retro Liberty Walk','MGT01464','Retro Liberty Walk','1:64','Red','MINI GT 官方產品目錄（2026 新品；官方頁面標示預購）','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGT01464','官方產品清單標示 Pre-Order（預購）；核對日期 2026-12-23','approved'),
('Honda Super-One Platinum White Pearl','MGT01463','MINI GT','1:64','Platinum White Pearl','MINI GT 官方產品目錄（2026 新品；官方頁面標示預購）','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGT01463','官方產品清單標示 Pre-Order（預購）；核對日期 2026-12-23','approved'),
('Lamborghini Countach 25th Anniversary Blu Acapulco Metallic','MGT01462','MINI GT','1:64','Blu Acapulco Metallic','MINI GT 官方產品目錄（2026 新品；官方頁面標示預購）','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGT01462','官方產品清單標示 Pre-Order（預購）；核對日期 2026-12-23','approved'),
('BMW Z8 Hellrot','MGT01461','MINI GT','1:64','Hellrot','MINI GT 官方產品目錄（2026 新品；官方頁面標示預購）','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGT01461','官方產品清單標示 Pre-Order（預購）；核對日期 2026-12-23','approved'),
('Lamborghini Revuelto Verde Citrea Matt','MGT01460','MINI GT','1:64','Verde Citrea Matt','MINI GT 官方產品目錄（2026 新品；官方頁面標示預購）','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGT01460','官方產品清單標示 Pre-Order（預購）；核對日期 2026-12-23','approved'),
('Toyota Alphard 40 KUHL Metallic Green','MGT01459','MINI GT','1:64','KUHL Metallic Green','MINI GT 官方產品目錄（2026 新品；官方頁面標示預購）','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGT01459','官方產品清單標示 Pre-Order（預購）；核對日期 2026-12-23','approved'),
('BMW M4 GT3 EVO #96 Turner Motorsport 2025 IMSA Long Beach','MGT01458','IMSA','1:64','Turner Motorsport #96','MINI GT 官方產品目錄（2026 新品；官方頁面標示預購）','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGT01458','官方產品清單標示 Pre-Order（預購）；核對日期 2026-12-23','approved'),
('Lamborghini Temerario GT3 #9 Pfaff Motorsports 2026 IMSA Sebring 12 Hrs','MGT01457','IMSA','1:64','Pfaff Motorsports #9','MINI GT 官方產品目錄（2026 新品；官方頁面標示預購）','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGT01457','官方產品清單標示 Pre-Order（預購）；核對日期 2026-12-23','approved'),
('Acura ARX-06 #60 Acura Meyer Shank Racing 2026 IMSA Daytona 24 Hrs','MGT01456','IMSA','1:64','Meyer Shank Racing #60','MINI GT 官方產品目錄（2026 新品；官方頁面標示預購）','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGT01456','官方產品清單標示 Pre-Order（預購）；核對日期 2026-12-23','approved'),
('McLaren F1 GTR #24 Gulf Racing 1995 Le Mans 24 Hrs','MGT01455','Le Mans','1:64','Gulf Racing #24','MINI GT 官方產品目錄（2026 新品；官方頁面標示預購）','https://minigt.tsm-models.com/index.php?action=product-search&keywords=MGT01455','官方產品清單標示 Pre-Order（預購）；核對日期 2026-12-23','approved')
) as v(product_name, product_number, series, scale, color_version, source_name, source_url, notes, status)
where not exists (
  select 1 from public.dcg_model_catalog c
  where c.brand='Mini GT' and c.product_number=v.product_number
);