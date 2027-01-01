import { useState } from 'react';
import { useTranslation } from 'react-i18next';
import { useListOrderEvents } from '@/api/generated/admin-orders/admin-orders';
import { formatDay, formatTime, type Locale } from '@/lib/format';
import { Button, Problem } from '@/ui/controls';

/** Who did what and when, read only when someone asks for it. */
export function History({ orderId }: { orderId: string }) {
  const { t, i18n } = useTranslation();
  const locale = i18n.language as Locale;
  const [open, setOpen] = useState(false);
  const events = useListOrderEvents(orderId, { query: { enabled: open } });
  return (
    <div className="mt-4 border-line border-t pt-2">
      <Button tone="quiet" className="ps-0" aria-expanded={open} onClick={() => setOpen(!open)}>
        {t('orders.history.title')} {open ? '−' : '+'}
      </Button>
      {open && events.error ? (
        <Problem
          message={t('errors.unknown')}
          traceId={events.error.traceId}
          onRetry={() => void events.refetch()}
        />
      ) : null}
      {open && events.data ? (
        <ol className="space-y-3 text-sm">
          {events.data.map((event) => {
            const reason = (event.data as { reason?: string } | null)?.reason;
            return (
              <li key={event.id}>
                <p className="font-medium">
                  {event.toStatus
                    ? t(`orders.exact.${event.toStatus}`)
                    : t(`orders.history.types.${event.type}`, { defaultValue: t('orders.history.changed') })}
                </p>
                <p className="text-muted text-xs">
                  {formatDay(event.at, locale)} · {formatTime(event.at, locale)} · <bdi>{event.actor}</bdi>
                </p>
                {reason ? (
                  <p className="text-xs">
                    <bdi>{reason}</bdi>
                  </p>
                ) : null}
              </li>
            );
          })}
        </ol>
      ) : null}
    </div>
  );
}
