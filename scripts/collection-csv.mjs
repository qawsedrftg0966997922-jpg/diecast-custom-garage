export function parseBackupCsv(source) {
  const text = String(source ?? '').replace(/^\uFEFF/, '');
  const rows = [];
  let row = [];
  let field = '';
  let quoted = false;
  let closedQuote = false;

  for (let i = 0; i < text.length; i += 1) {
    const ch = text[i];
    if (quoted) {
      if (ch === '"' && text[i + 1] === '"') {
        field += '"';
        i += 1;
      } else if (ch === '"') {
        quoted = false;
        closedQuote = true;
      } else {
        field += ch;
      }
    } else if (closedQuote) {
      if (ch === ',') {
        row.push(field);
        field = '';
        closedQuote = false;
      } else if (ch === '\n') {
        row.push(field);
        if (row.some(value => value !== '')) rows.push(row);
        row = [];
        field = '';
        closedQuote = false;
      } else if (ch !== '\r') {
        throw new Error('CSV 備份的引號格式不完整。');
      }
    } else if (ch === '"' && field === '') {
      quoted = true;
    } else if (ch === '"') {
      throw new Error('CSV 備份的引號格式不完整。');
    } else if (ch === ',') {
      row.push(field);
      field = '';
    } else if (ch === '\n') {
      row.push(field);
      if (row.some(value => value !== '')) rows.push(row);
      row = [];
      field = '';
    } else if (ch !== '\r') {
      field += ch;
    }
  }

  if (quoted) throw new Error('CSV 備份的引號格式不完整。');
  if (field !== '' || row.length) {
    row.push(field);
    if (row.some(value => value !== '')) rows.push(row);
  }
  if (rows.length < 2) throw new Error('CSV 備份沒有可匯入的資料列。');

  const keys = {
    '車款名稱': 'name',
    '產品編號': 'model_number',
    '品牌': 'brand',
    '系列／車系': 'series',
    '比例': 'scale',
    '收藏狀態': 'status',
    '持有數量': 'duplicate_count',
    '購入價格(NT$)': 'price',
    '購入日期': 'date',
    '市場參考價(NT$)': 'market_price',
    '車色／版本': 'color_version',
    '限量／特殊版': 'is_limited',
    '車況': 'condition_note',
    '盒況': 'box_condition',
    '購買店家': 'purchase_store',
    '個人評價': 'personal_rating',
    '是否公開': 'is_public',
    '備註': 'notes'
  };
  const headers = rows[0].map(value => String(value).trim());
  const mapped = headers.map(header => keys[header] || header);
  if (mapped.some(key => !String(key).trim())) throw new Error('CSV 備份包含空白欄位名稱，請先修正表頭。');
  if (new Set(mapped).size !== mapped.length) throw new Error('CSV 欄位名稱重複，請先整理表頭。');
  if (!mapped.includes('name')) throw new Error('CSV 欄位不正確，找不到「車款名稱」欄。');

  return rows.slice(1).map((values, index) => {
    if (values.length !== mapped.length) throw new Error('CSV 第 ' + (index + 2) + ' 列的欄位數量不一致。');
    return Object.fromEntries(mapped.map((key, column) => {
      let value = String(values[column] ?? '');
      if (/^'[\s]*(?:[=+@]|-)/.test(value)) value = value.slice(1);
      if (key === 'is_limited' || key === 'is_public') {
        const normalized = value.trim().toLowerCase();
        if (['是', '公開', 'true', '1'].includes(normalized)) value = true;
        else if (['否', '私人', 'false', '0', ''].includes(normalized)) value = false;
        else throw new Error('CSV 第 ' + (index + 2) + ' 列的布林欄位格式不正確。');
      }
      return [key, value];
    }));
  });
}
