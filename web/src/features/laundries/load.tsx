import { formatNumber, isolate } from '@/lib/format';

/** Pieces to wash now against pieces a day: amber above 80%, red above 100% (docs/04-web.md). */
export function Load({ load, capacity }: { load: number; capacity: number }) {
  const part = capacity > 0 ? load / capacity : 1;
  const color = part > 1 ? 'bg-red-700' : part > 0.8 ? 'bg-amber' : 'bg-navy';
  return (
    <div className="w-32">
      <span className={part > 1 ? 'font-semibold text-red-700' : ''}>
        {isolate(`${formatNumber(load)} / ${formatNumber(capacity)}`)}
      </span>
      <div className="mt-1 h-1.5 overflow-hidden rounded-full bg-line" aria-hidden="true">
        <div className={`h-full rounded-full ${color}`} style={{ width: `${Math.min(part, 1) * 100}%` }} />
      </div>
    </div>
  );
}
