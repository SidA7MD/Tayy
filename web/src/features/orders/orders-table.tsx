import type { KeyboardEvent } from 'react';
import { useTranslation } from 'react-i18next';
import type { AdminOrderRow } from '@/api/generated/thiyabiAPI.schemas';
import type { ApiError } from '@/api/http';
import { formatNumber, formatShortDay, formatWindow, type Locale } from '@/lib/format';
import { Badge } from '@/ui/badge';
import { Button, Problem } from '@/ui/controls';
import { badgeOf } from './status';

/** Arrows move, Enter opens. An estimated total is grey, a final one black, none is a dash. */
export function OrdersTable({
  rows,
  loading,
  error,
  onRetry,
  open,
  onOpen,
  onMore,
}: {
  rows: AdminOrderRow[];
  loading: boolean;
  error: ApiError | null;
  onRetry: () => void;
  open: string | null;
  onOpen: (code: string) => void;
  onMore?: () => void;
}) {
  const { t, i18n } = useTranslation();
  const locale = i18n.language as Locale;
  if (loading) {
    return (
      <div role="status" aria-label={t('common.loading')} className="space-y-3 py-2">
        {['a', 'b', 'c', 'd', 'e'].map((line) => (
          <div key={line} className="h-8 animate-pulse rounded-control bg-line" />
        ))}
      </div>
    );
  }
  if (error && rows.length === 0) {
    return <Problem message={t('errors.unknown')} traceId={error.traceId} onRetry={onRetry} />;
  }
  if (rows.length === 0) return <p className="py-8 text-center text-muted">{t('orders.empty')}</p>;

  const move = (event: KeyboardEvent<HTMLButtonElement>) => {
    const step = event.key === 'ArrowDown' ? 1 : event.key === 'ArrowUp' ? -1 : 0;
    if (!step) return;
    event.preventDefault();
    const codes = [...document.querySelectorAll<HTMLButtonElement>('[data-order]')];
    codes[codes.indexOf(event.currentTarget) + step]?.focus();
  };

  return (
    <div className="overflow-x-auto">
      <table className="w-full text-start text-sm">
        <thead className="text-muted text-xs">
          <tr className="border-line border-b">
            {['code', 'customer', 'pickup', 'bags', 'laundry', 'total', 'status'].map((column) => (
              <th key={column} scope="col" className="py-2 pe-3 text-start font-normal">
                {t(`orders.columns.${column}`)}
              </th>
            ))}
          </tr>
        </thead>
        <tbody>
          {rows.map((row) => {
            const badge = badgeOf(row);
            return (
              <tr
                key={row.id}
                className={`relative border-line border-b ${row.code === open ? 'bg-amber-soft' : 'hover:bg-page'}`}
              >
                <td className="py-3 pe-3 font-semibold">
                  {/* The button covers the whole line, so a click anywhere on it opens the order. */}
                  <button
                    type="button"
                    data-order={row.code}
                    aria-pressed={row.code === open}
                    dir="ltr"
                    className="rounded-control outline-offset-4 after:absolute after:inset-0"
                    onClick={() => onOpen(row.code)}
                    onKeyDown={move}
                  >
                    {row.code}
                  </button>
                </td>
                <td className="py-3 pe-3">
                  <bdi>{row.customer}</bdi>
                </td>
                <td className="whitespace-nowrap py-3 pe-3">
                  {formatShortDay(row.pickupFrom, locale)}
                  <span className="block text-muted text-xs">
                    {formatWindow(row.pickupFrom, row.pickupTo, locale)}
                  </span>
                </td>
                <td className="py-3 pe-3">{row.bags}</td>
                <td className="py-3 pe-3">{row.laundry ?? '—'}</td>
                <td
                  className={`py-3 pe-3 ${row.totalIsFinal ? '' : 'text-muted'}`}
                  title={row.total === null || row.totalIsFinal ? undefined : t('orders.estimate')}
                >
                  {row.total === null ? '—' : formatNumber(row.total)}
                </td>
                <td className="py-3">
                  <Badge tone={badge.tone}>{t(badge.key)}</Badge>
                  {row.late && row.lateReason !== 'no_driver' ? (
                    <span className="ms-2 font-medium text-red-800 text-xs">{t('orders.late')}</span>
                  ) : null}
                  {row.lateReason ? (
                    <span className="mt-1 block text-red-800 text-xs">
                      {t(`orders.lateReasons.${row.lateReason}.why`)}
                    </span>
                  ) : null}
                </td>
              </tr>
            );
          })}
        </tbody>
      </table>
      {onMore ? (
        <Button tone="quiet" className="mt-2" onClick={onMore}>
          {t('orders.more')}
        </Button>
      ) : null}
    </div>
  );
}
