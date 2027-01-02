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
/** For a narrow column: "sam. 2 janv.". */
export const formatShortDay = (iso: string, l: Locale) =>
  new Intl.DateTimeFormat(tag(l), {
    ...zone,
    weekday: l === 'ar' ? 'long' : 'short',
    day: 'numeric',
    month: l === 'ar' ? 'long' : 'short',
  }).format(new Date(iso));
export const formatTime = (iso: string, l: Locale) =>
  new Intl.DateTimeFormat(tag(l), { ...zone, hour: 'numeric', minute: '2-digit' }).format(new Date(iso));
/** The hours of a window as in the designs: "16h – 18h", and "4:00 م – 6:00 م" in Arabic. */
export function formatWindow(from: string, to: string, l: Locale): string {
  const hour = (iso: string) => {
    if (l === 'ar') return formatTime(iso, l);
    const at = new Date(iso); // Nouakchott is UTC+0 all year
    const minutes = at.getUTCMinutes();
    return `${at.getUTCHours()}h${minutes ? String(minutes).padStart(2, '0') : ''}`;
  };
  return `${hour(from)} – ${hour(to)}`;
}
/** The day it is in Nouakchott, which is UTC+0 all year: 2027-01-01. */
export const today = () => new Date().toISOString().slice(0, 10);
/** The name of a day of the week, from the API's number: 0 is Sunday. */
export const formatWeekday = (weekday: number, l: Locale) =>
  // 2 January 2000 was a Sunday.
  new Intl.DateTimeFormat(tag(l), { ...zone, weekday: 'long' }).format(
    new Date(Date.UTC(2000, 0, 2 + weekday)),
  );
