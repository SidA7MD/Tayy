import { useEffect } from 'react';
import { useTranslation } from 'react-i18next';
import { Link } from 'react-router';
import { useListAdminOrders } from '@/api/generated/admin-orders/admin-orders';

const most = 99;

/** On every page: new orders wait for a laundry and a driver. They are not late yet, and sending them is the next thing to do. */
export function ToSendAlert() {
  const { t } = useTranslation();
  const placed = useListAdminOrders(
    { status: 'placed', limit: most + 1 },
    { query: { refetchInterval: 30_000, refetchIntervalInBackground: true } },
  );
  const count = placed.data?.items.length ?? 0;
  if (count === 0) return null;
  return (
    <Link
      to="/orders?status=toSend"
      role="status"
      className="mb-4 flex items-center gap-2 rounded-control border border-amber bg-amber-soft px-4 py-2.5 font-semibold text-sm"
    >
      <span aria-hidden="true" className="size-2 rounded-full bg-amber" />
      {t('shell.toSend', { count, shown: count > most ? `${most}+` : String(count) })}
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
