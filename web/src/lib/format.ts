export type Locale = 'fr' | 'ar';

// U+00A0, not an ordinary space: in right-to-left text an ordinary space turns 22 560 into 560 22.
const GAP = '\u00a0';
// Keeps "+222 45…", "86 / 150" and "−50" in order inside Arabic text.
export const isolate = (s: string) => `\u2066${s}\u2069`;

export function formatNumber(n: number): string {
  const digits = String(Math.abs(Math.trunc(n))).replace(/\B(?=(\d{3})+(?!\d))/g, GAP);
  return n < 0 ? isolate(`\u2212${digits}`) : digits;
}
export function formatMoney(n: number, locale: Locale): string {
  return `${formatNumber(n)}${GAP}${locale === 'ar' ? 'أوقية' : 'MRU'}`;
}
export function formatPhone(e164: string): string {
  return isolate(e164.replace(/^(\+222)(\d\d)(\d\d)(\d\d)(\d\d)$/, `$1${GAP}$2${GAP}$3${GAP}$4${GAP}$5`));
}
// "ar", not "ar-MR": the Mauritanian locale prints ٣٠ دجمبر instead of 30 ديسمبر.
const tag = (l: Locale) => (l === 'ar' ? 'ar-u-nu-latn' : 'fr');
const zone = { timeZone: 'Africa/Nouakchott' } as const;
export const formatDay = (iso: string, l: Locale) =>
  new Intl.DateTimeFormat(tag(l), { ...zone, weekday: 'long', day: 'numeric', month: 'long' }).format(
    new Date(iso),
  );
export const formatTime = (iso: string, l: Locale) =>
  new Intl.DateTimeFormat(tag(l), { ...zone, hour: 'numeric', minute: '2-digit' }).format(new Date(iso));
