/** The end of the last Wednesday, which is when Thursday starts. Nouakchott is UTC+0 all year. */
export function lastCutoff(now = new Date()): string {
  const day = new Date(Date.UTC(now.getUTCFullYear(), now.getUTCMonth(), now.getUTCDate()));
  day.setUTCDate(day.getUTCDate() - ((day.getUTCDay() + 7 - 4) % 7));
  return day.toISOString();
}
