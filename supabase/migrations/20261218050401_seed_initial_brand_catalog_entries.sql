with seed(brand,product_name,product_number,series,scale,color_version,source_name,source_url,notes) as (values
('Tomica','NISSAN ARIYA（Tomica No.64）','No.64 / Item 143536','Tomica No.1–120','依車款而異','金色／黑色車頂','Takara Tomy Asia 官方產品頁','https://www.takaratomyasia.com/en/toys/tomica/tomica-no1-120/tomica-no64-nissan-ariya','官方頁列出商品編號 143536；Tomica 不同車款比例並非固定 1:64。'),
('Tomica Limited Vintage','Toyopet Crown Black','TLV-147a','Tomica Limited Vintage','1:64','黑色','MILESTONE 商品資料','https://b2b.mile-stone.jp/en/products/groups/18091','商品頁列出 TLV-147a 與 1/64 比例。'),
('Mini GT','Hyundai IONIQ 5 TAXI','MGT01466','Mini GT','1:64','橘色','MINI GT 官方產品目錄','https://minigt.tsm-models.com/index.php?action=product-list&b_id=13','官方產品目錄列出 MGT01466。'),
('Tarmac Works','Pagani Zonda R Matte Exposed Carbon Fiber','T64G-TL015-BCF','GLOBAL64','1:64','霧面裸碳纖維','Syntax Diecast 型號指南','https://syntaxdiecast.com/guides/tarmac-works-guide/','型號與系列依公開型號指南建檔，非品牌官方產品頁。'),
('INNO64','Ferrari F40 Liberty Walk Tokyo Auto Salon 2024 Edition','IN64-LBWKF40-TAS24','Tokyo Auto Salon 2024','1:64','Liberty Walk 特別塗裝','Syntax Diecast 型號指南','https://syntaxdiecast.com/guides/inno64-guide/','型號依公開型號指南建檔，非品牌官方產品頁。'),
('POP RACE','POP RACE x Enigma RWB 997 Purple','PRE0015','POP RACE x Enigma','1:64','紫色','POP RACE WORLD JAPAN 商品頁','https://www.poprace.jp/view/item/000000000322','官方商品頁列出產品編號 PRE0015 與 1:64 比例。'),
('Para64','Toyota Hilux Champ Tamaraw Super White','PB-65703','Para64','1:64','Super White','BTL Miniatures 商品目錄','https://btlminiatures.com/shop/brands/para64/','經銷商品目錄列出 PB-65703。'),
('Hobby Japan','Honda Prelude XX AB Early Type Silver Metallic','HJ641086AS','HJ64','1:64','Silver Metallic','HobbySearch 商品頁','https://www.1999.co.jp/eng/11253491','商品頁列出 Hobby Japan、1/64 與型號 HJ641086AS。'),
('Kyosho','HKS Skyline GT-R Gr.A 1993','K07012LF','Kyosho Mini Car & Book No.25','1:64',null,'KYOSHO America 官方 1:64 目錄','https://kyoshoamerica.com/display-car-models/1-64.html','官方目錄列出商品名稱與型號 K07012LF。'),
('LCD Models','Lamborghini Revuelto Ice Blue','LCD64042-IB','LCD Models','1:64','Ice Blue','LiveCarModel 商品目錄','https://livecarmodel.com/brands/lcd-models','商品目錄列出 LCD64042-IB。'),
('AR Box','Land Rover Defender 110 & 90 - 2020','610000-009','AR Box','1:64',null,'Almost Real 官方品牌消息','https://www.armodel.com.cn/news/detail.html?id=36','品牌官方消息列出首款 AR Box 1/64 Defender 產品款號 610000-009。'),
('Bburago','Ferrari LaFerrari Red','BB18-56001','Bburago','1:64','紅色','Astra 商品資料','https://www.astramodel.cz/en/catalog/bburago/bburago-ferrari-laferrari-1-64-red-p59834.html','商品資料列出 Bburago 18-56001 與 1:64 比例。')
)
insert into public.dcg_model_catalog (brand,product_name,product_number,series,scale,color_version,source_name,source_url,notes,submitted_by,status)
select s.brand,s.product_name,s.product_number,s.series,s.scale,s.color_version,s.source_name,s.source_url,s.notes,null,'approved'
from seed s
where not exists (select 1 from public.dcg_model_catalog c where c.brand=s.brand and c.product_number=s.product_number);