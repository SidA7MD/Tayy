import type { ReactNode } from 'react';

export type Tone = 'amber' | 'orange' | 'blue' | 'green' | 'red';

const looks: Record<Tone, string> = {
  amber: 'bg-badge-amber text-badge-amber-text',
  orange: 'bg-badge-orange text-badge-orange-text',
  blue: 'bg-badge-blue text-badge-blue-text',
  green: 'bg-badge-green text-badge-green-text',
  red: 'bg-badge-red text-badge-red-text',
};

/** A state, in its color. Always with words: color alone never carries the meaning. */
export function Badge({ tone, children }: { tone: Tone; children: ReactNode }) {
  return (
    <span
      className={`inline-block whitespace-nowrap rounded-full px-2.5 py-1 font-medium text-xs ${looks[tone]}`}
    >
      {children}
    </span>
  );
}
