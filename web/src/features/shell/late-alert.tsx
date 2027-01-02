import { useEffect } from 'react';
import { useTranslation } from 'react-i18next';
import { Link } from 'react-router';
import { useGetEvening, useListAdminOrders } from '@/api/generated/admin-orders/admin-orders';
import { formatTime, type Locale } from '@/lib/format';

const most = 99;
const everyMinute = { query: { refetchInterval: 60_000, refetchIntervalInBackground: true } };

/**
 * On every page: new orders wait for a laundry and a driver. With a plan they wait together until booking closes, so before
 * that there is nothing to say.
 */
export function ToSendAlert() {
  const { t } = useTranslation();
  const placed = useListAdminOrders(
    { status: 'placed', limit: most + 1 },
    { query: { refetchInterval: 30_000, refetchIntervalInBackground: true } },
  );
  const evening = useGetEvening(everyMinute).data;
  const count = placed.data?.items.length ?? 0;
  if (count === 0 || (evening?.planned && evening.booking.state !== 'closed')) return null;
  return (
    <Link
      to={evening?.planned ? '/evening' : '/orders?status=toSend'}
      role="status"
      className="mb-4 flex items-center gap-2 rounded-control border border-amber bg-amber-soft px-4 py-2.5 font-semibold text-sm"
    >
      <span aria-hidden="true" className="size-2 rounded-full bg-amber" />
      {t('shell.toSend', { count, shown: count > most ? `${most}+` : String(count) })}
    </Link>
  );
}

/** On every page, until it is done: the apps still follow the old hours. */
export function PlanAlert() {
  const { t } = useTranslation();
  const evening = useGetEvening(everyMinute).data;
  if (!evening || evening.planned) return null;
  return (
    <Link
      to="/app-control/plan"
      role="status"
      className="mb-4 flex items-center gap-2 rounded-control border border-red-700 bg-card px-4 py-2.5 font-semibold text-red-700 text-sm"
    >
      <span aria-hidden="true" className="size-2 rounded-full bg-red-700" />
      {t('shell.noPlan')}
    </Link>
  );
}

/** On every page, in time to call: what the laundries have not finished for tonight. */
export function NotReadyAlert() {
  const { t, i18n } = useTranslation();
  const evening = useGetEvening(everyMinute).data;
  const count = evening?.laundries.reduce((sum, one) => sum + one.notReady.length, 0) ?? 0;
  if (!evening?.warnAt || !evening.readyBy || count === 0) return null;
  const now = Date.now();
  if (now < Date.parse(evening.warnAt) || now > Date.parse(evening.readyBy)) return null; // then they are late
  return (
    <Link
      to="/evening"
      role="status"
      className="mb-4 flex items-center gap-2 rounded-control border border-amber bg-amber-soft px-4 py-2.5 font-semibold text-sm"
    >
      <span aria-hidden="true" className="size-2 rounded-full bg-amber" />
      {t('shell.notReady', { count, time: formatTime(evening.readyBy, i18n.language as Locale) })}
    </Link>
  );
}

/** On every page: how many orders are behind, and one tap to see them. The tab of the browser says it too. */
export function LateAlert() {
  const { t } = useTranslation();
  const late = useListAdminOrders(
    { status: 'late', limit: most + 1 },
    { query: { refetchInterval: 60_000, refetchIntervalInBackground: true } },
  );
  const count = late.data?.items.length ?? 0;
  const shown = count > most ? `${most}+` : String(count);

  useEffect(() => {
    const before = document.title;
    if (count > 0) document.title = `(${shown}) ${before}`;
    return () => {
      document.title = before;
    };
  }, [count, shown]);

  if (count === 0) return null;
  return (
    <Link
      to="/orders?status=late"
      role="status"
      className="mb-4 flex items-center gap-2 rounded-control border border-red-700 bg-card px-4 py-2.5 font-semibold text-red-700 text-sm"
    >
      <span aria-hidden="true" className="size-2 rounded-full bg-red-700" />
      {t('shell.late', { count, shown })}
    </Link>
  );
}
