import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { dirname, resolve } from 'node:path';

const root = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const file = resolve(root, 'data/car-specs.json');
const data = JSON.parse(readFileSync(file, 'utf8'));
const required = ['id','brand','model','trim','price','body','fuel','engine','power','torque','gearbox','drive','dimensions','wheelbase','checked','source','sourceType','origin'];
const errors = [];
const seen = new Set();
const warnings = [];
const seenVariants = new Set();
const validDate = value => {
  if (!/^\d{4}-\d{2}-\d{2}$/.test(String(value || ''))) return false;
  const date = new Date(value + 'T00:00:00Z');
  return !Number.isNaN(date.getTime()) && date.toISOString().slice(0, 10) === value;
};
if (!Array.isArray(data.items) || data.items.length === 0) errors.push('items 必須是非空陣列');
if (!validDate(data.updated)) errors.push('updated 必須是有效 YYYY-MM-DD 日期');
for (const [index, item] of (data.items || []).entries()) {
  const label = item.id || `第 ${index + 1} 筆`;
  if (!item || typeof item !== 'object' || Array.isArray(item)) {
    errors.push(`${label}: 車型資料必須是物件`);
    continue;
  }
  for (const key of required) {
    if (item[key] === null || item[key] === undefined || String(item[key]).trim() === '' || String(item[key]).trim() === '—') {
      errors.push(`${label}: 缺少必要欄位 ${key}`);
    }
  }
  if (item.id && seen.has(item.id)) errors.push(`重複車型 ID：${item.id}`);
  if (item.id) seen.add(item.id);
  const variantKey = [item.brand, item.model, item.trim].map(value => String(value || '').trim().toLocaleLowerCase()).join('|');
  if (item.brand && item.model && item.trim && seenVariants.has(variantKey)) errors.push(`${label}: 品牌、車系與編成組合重複`);
  if (variantKey && item.brand && item.model && item.trim) seenVariants.add(variantKey);
  if (item.source && !/^https:\/\//i.test(item.source)) errors.push(`${label}: 來源網址必須使用 HTTPS`);
  if (item.priceSource && !/^https:\/\//i.test(item.priceSource)) errors.push(`${label}: 價格來源網址必須使用 HTTPS`);
  if (!Object.prototype.hasOwnProperty.call(item, 'priceValue')) {
    errors.push(`${label}: 必須明確提供 priceValue（未公布價格請填 null）`);
  } else if (item.priceValue !== null &&
      (typeof item.priceValue !== 'number' || !Number.isFinite(item.priceValue) || item.priceValue < 0)) {
    errors.push(`${label}: priceValue 必須是非負數字或 null`);
  }
  if (item.priceValue === null && !/(未公布|待確認|洽詢|依編成)/i.test(String(item.price || ''))) {
    errors.push(`${label}: 售價未提供數值，但 price 欄位沒有說明待確認狀態`);
  }
  if (!validDate(item.checked)) errors.push(`${label}: checked 必須是有效 YYYY-MM-DD 日期`);
  else if (validDate(data.updated) && item.checked > data.updated) errors.push(`${label}: checked 不可晚於資料庫更新日期`);
  if (item.origin && !/(國產|進口)/.test(item.origin)) errors.push(`${label}: origin 必須標示國產或進口`);
  if (/待補充確認|待逐車核對|待核實|待補/.test(item.sourceType || '')) warnings.push(label);
  if (item.priceValue === null) warnings.push(label + '（售價尚未公布／需詢價）');
  if (/^(依編成|待確認|待補|未公布|—)$/.test(String(item.power || '').trim())) warnings.push(label + '（馬力待拆分）');
  if (/^(依編成|待確認|待補|未公布|—)$/.test(String(item.torque || '').trim()) || /未公布|未列/.test(String(item.torque || ''))) warnings.push(label + '（扭力待補）');
}
if (errors.length) {
  console.error(`車型資料檢查失敗（${errors.length} 項）：`);
  for (const error of errors) console.error(`- ${error}`);
  process.exitCode = 1;
} else {
  const brands = new Set(data.items.map(item => item.brand)).size;
  const uniqueModels = new Set(data.items.map(item => item.brand + '|' + item.model)).size;
  const review = new Set(warnings).size;
  console.log(`車型資料檢查通過：${data.items.length} 筆編成、${uniqueModels} 個品牌車系組合、${brands} 個品牌；${review} 筆仍有待人工複核或補足動力細節。`);
}
