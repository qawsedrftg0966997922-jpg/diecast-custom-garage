import { readFileSync } from 'node:fs';

const read = path => readFileSync(new URL(path, import.meta.url), 'utf8');
const collection = read('../collection.html');
const catalog = read('../brand-catalog.html');
const migration = read('../supabase/migrations/20261223031902_expand_dcg_model_catalog_brand_support.sql');

const optionBlock = collection.match(/<datalist id="brandOptions">([\\s\\S]*?)<\\/datalist>/);
const catalogArray = catalog.match(/const brands=(\\[[^;]+\\]);/);
const sqlArray = migration.match(/check \\(brand = any \\(array\\[([\\s\\S]*?)\\]\\)\\)/i);
const errors = [];

if (!optionBlock) errors.push('collection.html 找不到 brandOptions datalist');
if (!catalogArray) errors.push('brand-catalog.html 找不到品牌陣列');
if (!sqlArray) errors.push('Supabase migration 找不到品牌 CHECK 清單');

if (!errors.length) {
  const collectionBrands = [...optionBlock[1].matchAll(/<option value="([^"]+)">/g)].map(match => match[1]);
  const catalogBrands = JSON.parse(catalogArray[1]);
  const databaseBrands = [...sqlArray[1].matchAll(/'((?:[^']|'')*)'::text/g)].map(match => match[1].replace(/''/g, "'"));
  const unique = values => [...new Set(values)].sort();
  const same = (a, b) => JSON.stringify(unique(a)) === JSON.stringify(unique(b));
  if (new Set(collectionBrands).size !== collectionBrands.length) errors.push('收藏管理品牌選項有重複項目');
  if (new Set(catalogBrands).size !== catalogBrands.length) errors.push('品牌資料庫品牌選項有重複項目');
  if (!same(collectionBrands, catalogBrands)) errors.push('收藏管理與品牌資料庫品牌清單不一致');
  if (!same(catalogBrands, databaseBrands)) errors.push('前端品牌清單與 Supabase CHECK 約束不一致');
  if (databaseBrands.length !== unique(databaseBrands).length) errors.push('Supabase 品牌約束有重複項目');
  if (!catalogBrands.includes('其他')) errors.push('品牌清單必須保留「其他」選項');
  if (errors.length === 0) console.log('品牌清單驗證通過：' + catalogBrands.length + ' 個品牌，收藏管理、車款資料庫與 Supabase 約束一致。');
}

if (errors.length) {
  console.error('品牌清單驗證失敗：');
  errors.forEach(error => console.error('- ' + error));
  process.exitCode = 1;
}
