import test from 'node:test';
import assert from 'node:assert/strict';
import { parseBackupCsv } from '../scripts/collection-csv.mjs';

const headers = '車款名稱,產品編號,品牌,是否公開,限量／特殊版,備註';

test('支援 UTF-8 BOM 與 Windows CRLF', () => {
  const result = parseBackupCsv('\uFEFF' + headers + '\r\n"S680","MGT-001","Mini GT","私人","否","備註"\r\n');
  assert.equal(result[0].name, 'S680');
  assert.equal(result[0].is_public, false);
  assert.equal(result[0].is_limited, false);
});

test('保留含逗號、雙引號與換行的欄位', () => {
  const result = parseBackupCsv(headers + '\n"車款, 特別版","No. 1","Tomica","公開","是","他說 ""漂亮""\n第二行"');
  assert.equal(result[0].name, '車款, 特別版');
  assert.equal(result[0].notes, '他說 "漂亮"\n第二行');
  assert.equal(result[0].is_public, true);
});

test('移除匯出時用來防止試算表公式執行的前綴', () => {
  const result = parseBackupCsv(`車款名稱,備註\n"安全名稱","'= +@"`);
  assert.equal(result[0].notes, '= +@');
  const spaced = parseBackupCsv(`車款名稱,備註\n"安全名稱","'  =SUM(A1:A2)"`);
  assert.equal(spaced[0].notes, '  =SUM(A1:A2)');
});

test('拒絕未結束的引號與不一致欄位', () => {
  assert.throws(() => parseBackupCsv('車款名稱,備註\n"S680,x'), /引號格式不完整/);
  assert.throws(() => parseBackupCsv('車款名稱,備註\n"S680","x",多餘欄'), /欄位數量不一致/);
});

test('拒絕缺少車款名稱欄、空白欄名或重複欄位', () => {
  assert.throws(() => parseBackupCsv('車款名稱,車款名稱\n"Tomica","Mini GT"'), /欄位名稱重複/);
  assert.throws(() => parseBackupCsv('品牌,編號\n"Tomica","001"'), /找不到「車款名稱」欄/);
  assert.throws(() => parseBackupCsv('車款名稱,\n"Tomica","001"'), /空白欄位名稱/);
});

test('拒絕未成對或出現在欄位中間的引號與欄位缺漏', () => {
  assert.throws(() => parseBackupCsv('車款名稱,備註\nTom"ica,備註'), /引號格式不完整/);
  assert.throws(() => parseBackupCsv('車款名稱,備註\n"Tomica"'), /欄位數量不一致/);
});
