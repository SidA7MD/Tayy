import type { ReactNode } from 'react';
import { useTranslation } from 'react-i18next';
import type { ApiError } from '@/api/http';
import { Problem } from './controls';

/** The faces of a list or a page before its data: loading, then an error with "try again". */
export function Loaded<T>({
  query,
  children,
}: {
  query: { data: T | undefined; error: unknown; refetch: () => unknown };
  children: (data: T) => ReactNode;
}) {
  const { t } = useTranslation();
  if (query.data !== undefined) return children(query.data);
  if (query.error) {
    return (
      <Problem
        message={t('errors.unknown')}
        traceId={(query.error as ApiError).traceId}
        onRetry={() => void query.refetch()}
      />
    );
  }
  return (
    <div role="status" aria-label={t('common.loading')} className="space-y-3 py-2">
      {['a', 'b', 'c', 'd'].map((line) => (
        <div key={line} className="h-8 animate-pulse rounded-control bg-line" />
      ))}
    </div>
  );
}

/** The cream sheet that holds a table or a form. */
export function Sheet({ children, className = '' }: { children: ReactNode; className?: string }) {
  return <div className={`mt-4 rounded-card border border-line bg-card p-4 ${className}`}>{children}</div>;
}

export function Table({ columns, children }: { columns: string[]; children: ReactNode }) {
  return (
    <div className="overflow-x-auto">
      <table className="w-full text-start text-sm">
        <thead className="text-muted text-xs">
          <tr className="border-line border-b">
            {columns.map((column) => (
              <th key={column} scope="col" className="py-2 pe-3 text-start font-normal">
                {column}
              </th>
            ))}
          </tr>
        </thead>
        <tbody>{children}</tbody>
      </table>
    </div>
  );
}
