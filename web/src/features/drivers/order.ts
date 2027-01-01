/** The list with one row moved to the place of another: the others keep their order. */
export function moved<T extends { id: string }>(rows: T[], from: string, to: string): T[] {
  const start = rows.findIndex((row) => row.id === from);
  const end = rows.findIndex((row) => row.id === to);
  const row = rows[start];
  if (!row || end < 0) return rows;
  const next = rows.filter((one) => one.id !== from);
  next.splice(end, 0, row);
  return next;
}
