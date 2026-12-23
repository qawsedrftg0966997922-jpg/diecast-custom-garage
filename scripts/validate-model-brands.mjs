import { readFileSync } from 'node:fs';

const read = path => readFileSync(new URL(path, import.meta.url), 'utf8');
const collection = read('../collection.html');
const catalog = read('../brand-catalog.html');
const migration = read('../supabase/migrations/20261223032917_allow_custom_model_catalog_brands.sql');

const optionBlock = collection.match(/<datalist id="brandOptions">([\s\S]*?)<\/datalist>/);
const catalogArray = catalog.match(/const brands=(\[[^;]+\]);/);
const flexibleBrandCheck = /check \(char_length\(btrim\(brand\)\) between 1 and 60\)/i.test(migration);
const errors = [];

if (!optionBlock) errors.push('collection.html 找不到 brandOptions datalist');
if (!catalogArray) errors.push('brand-catalog.html 找不到品牌陣列');
if (!flexibleBrandCheck) errors.push('Supabase migration 未允許 1 至 60 字的自訂品牌名稱');
if (!catalog.includes('id="customBrand"') || !catalog.includes('maxlength="60"')) errors.push('品牌資料庫缺少自訂品牌輸入欄位或長度限制');

if (!errors.length) {
  const collectionBrands = [...optionBlock[1].matchAll(/<option value="([^"]+)">/g)].map(match => match[1]);
  const catalogBrands = JSON.parse(catalogArray[1]);
  const unique = values => [...new Set(values)].sort();
  const same = (a, b) => JSON.stringify(unique(a)) === JSON.stringify(unique(b));
  if (new Set(collectionBrands).size !== collectionBrands.length) errors.push('收藏管理品牌選項有重複項目');
  if (new Set(catalogBrands).size !== catalogBrands.length) errors.push('品牌資料庫品牌選項有重複項目');
  if (!same(collectionBrands, catalogBrands)) errors.push('收藏管理與品牌資料庫品牌清單不一致');
  if (!catalogBrands.includes('其他')) errors.push('品牌清單必須保留「其他」選項');
  if (errors.length === 0) console.log('品牌清單驗證通過：' + catalogBrands.length + ' 個常用品牌選項，並支援自訂品牌名稱（1–60 字）。');
}

if (errors.length) {
  console.error('品牌清單驗證失敗：');
  errors.forEach(error => console.error('- ' + error));
  process.exitCode = 1;
}
