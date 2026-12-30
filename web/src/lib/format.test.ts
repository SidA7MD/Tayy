import { formatDay, formatMoney, formatNumber, formatPhone, formatTime } from './format';

test('numbers match the designs', () => {
  expect(formatMoney(638, 'fr')).toBe('638\u00a0MRU');
  expect(formatMoney(22560, 'ar')).toBe('22\u00a0560\u00a0أوقية');
  expect(formatNumber(1254)).toBe('1\u00a0254');
  expect(formatNumber(1234567)).toBe('1\u00a0234\u00a0567');
  expect(formatNumber(-50)).toBe('\u2066\u221250\u2069');
  expect(formatPhone('+22245000000')).toBe('\u2066+222\u00a045\u00a000\u00a000\u00a000\u2069');
});
test('dates use 0-9 and ديسمبر', () => {
  expect(formatDay('2026-12-30T16:00:00Z', 'ar')).toBe('الأربعاء، 30 ديسمبر');
  expect(formatDay('2026-12-30T16:00:00Z', 'fr')).toBe('mercredi 30 décembre');
  expect(formatTime('2026-12-30T16:20:00Z', 'fr')).toBe('16:20');
  expect(formatTime('2026-12-30T16:20:00Z', 'ar')).toBe('4:20 م');
});
test('Arabic plurals', () => {
  const p = new Intl.PluralRules('ar');
  expect([1, 2, 3, 10, 11, 99, 100].map((n) => p.select(n))).toEqual([
    'one',
    'two',
    'few',
    'few',
    'many',
    'many',
    'other',
  ]);
});
