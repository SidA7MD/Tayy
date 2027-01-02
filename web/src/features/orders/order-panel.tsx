import { useQueryClient } from '@tanstack/react-query';
import { type ReactNode, useEffect, useState } from 'react';
import { useTranslation } from 'react-i18next';
import {
  getGetAdminOrderQueryKey,
  getListAdminOrdersQueryKey,
  getListOrderEventsQueryKey,
  useGetAdminOrder,
} from '@/api/generated/admin-orders/admin-orders';
import type { AdminOrder } from '@/api/generated/thiyabiAPI.schemas';
import { RefundDialog } from '@/features/finance/refund-dialog';
import { formatDay, formatMoney, formatPhone, formatWindow, type Locale } from '@/lib/format';
import { Badge } from '@/ui/badge';
import { Button, Problem } from '@/ui/controls';
import { AdjustDialog } from './adjust-dialog';
import { CorrectDialog } from './correct-dialog';
import { DispatchForm } from './dispatch-form';
import { EditDialog } from './edit-dialog';
import { History } from './history';
import { badgeOf } from './status';
import { WayBackForm } from './way-back-form';

/** The side panel of one order. It follows the state, and shows only the buttons that `actions` allows. */
export function OrderPanel({
  code,
  orderId,
  missing,
  onClose,
}: {
  code: string;
  orderId?: string;
  missing: boolean;
  onClose: () => void;
}) {
  const { t } = useTranslation();
  const queries = useQueryClient();
  const order = useGetAdminOrder(orderId ?? '', { query: { enabled: !!orderId, staleTime: 10_000 } });
  const [dialog, setDialog] = useState<'edit' | 'correct' | 'adjust' | 'refund'>();

  useEffect(() => {
    const onKey = (event: KeyboardEvent) => {
      if (event.key === 'Escape') onClose();
    };
    document.addEventListener('keydown', onKey);
    return () => document.removeEventListener('keydown', onKey);
  }, [onClose]);

  /** After a change: the panel shows the API's answer at once, the table and the history read again. */
  const changed = (next: AdminOrder) => {
    queries.setQueryData(getGetAdminOrderQueryKey(next.id), next);
    void queries.invalidateQueries({ queryKey: getListAdminOrdersQueryKey() });
    void queries.invalidateQueries({ queryKey: getListOrderEventsQueryKey(next.id) });
    setDialog(undefined);
  };

  const reload = () => void order.refetch();
  const badge = order.data && badgeOf(order.data);
  const paid = order.data?.payments.find((payment) => payment.status === 'confirmed');

  return (
    <aside
      aria-label={t('orders.panel.title', { code })}
      className="fixed inset-y-0 end-0 z-10 w-full max-w-sm overflow-y-auto border border-line bg-card p-4 min-[900px]:sticky min-[900px]:top-6 min-[900px]:max-h-[calc(100vh-3rem)] min-[900px]:w-72 min-[900px]:shrink-0 min-[900px]:rounded-card xl:w-80"
    >
      <div className="flex items-center gap-2">
        <h2 dir="ltr" className="font-semibold text-lg">
          {code}
        </h2>
        {badge ? <Badge tone={badge.tone}>{t(badge.key)}</Badge> : null}
        <Button tone="quiet" className="ms-auto" aria-label={t('common.close')} onClick={onClose}>
          ✕
        </Button>
      </div>
      {missing ? (
        <p className="mt-4 text-muted">{t('errors.not_found')}</p>
      ) : order.error ? (
        <div className="mt-4">
          <Problem message={t('errors.unknown')} traceId={order.error.traceId} onRetry={reload} />
        </div>
      ) : order.data ? (
        <>
          {order.data.lateReason ? (
            <div role="status" className="mt-3 rounded-control border border-red-700 p-3 text-sm">
              <p className="font-semibold text-red-800">
                {t('orders.late')} · {t(`orders.lateReasons.${order.data.lateReason}.why`)}
              </p>
              <p className="mt-1">{t(`orders.lateReasons.${order.data.lateReason}.what`)}</p>
            </div>
          ) : null}
          <Facts order={order.data} />
          <Issues order={order.data} />
          {order.data.actions.includes('dispatch') ? (
            <DispatchForm key={order.data.id} order={order.data} onChanged={changed} onStale={reload} />
          ) : null}
          {order.data.actions.includes('plan_delivery') ? (
            <WayBackForm
              key={`${order.data.id}-${order.data.driver}`}
              order={order.data}
              onChanged={changed}
            />
          ) : null}
          <div className="mt-4 space-y-2">
            {order.data.actions.some((action) => action === 'edit' || action === 'cancel') ? (
              <Button tone="outline" className="w-full" onClick={() => setDialog('edit')}>
                {t('orders.panel.editOrCancel')}
              </Button>
            ) : null}
            {order.data.actions.includes('adjust_price') ? (
              <Button tone="quiet" className="w-full" onClick={() => setDialog('adjust')}>
                {t('orders.adjust.button')}
              </Button>
            ) : null}
            {order.data.actions.includes('refund') && paid ? (
              <Button tone="quiet" className="w-full" onClick={() => setDialog('refund')}>
                {t('finance.refund.button')}
              </Button>
            ) : null}
            {order.data.actions.includes('correct') ? (
              <Button tone="quiet" className="w-full" onClick={() => setDialog('correct')}>
                {t('orders.panel.correct')}
              </Button>
            ) : null}
          </div>
          <History orderId={order.data.id} />
          {dialog === 'edit' ? (
            <EditDialog
              order={order.data}
              onChanged={changed}
              onStale={reload}
              onClose={() => setDialog(undefined)}
            />
          ) : null}
          {dialog === 'adjust' ? (
            <AdjustDialog order={order.data} onChanged={changed} onClose={() => setDialog(undefined)} />
          ) : null}
          {dialog === 'refund' && paid ? (
            <RefundDialog
              paymentId={paid.id}
              orderCode={order.data.code}
              paid={paid.amount}
              onClose={() => setDialog(undefined)}
            />
          ) : null}
          {dialog === 'correct' ? (
            <CorrectDialog order={order.data} onChanged={changed} onClose={() => setDialog(undefined)} />
          ) : null}
        </>
      ) : (
        <div role="status" aria-label={t('common.loading')} className="mt-4 space-y-3">
          {['a', 'b', 'c', 'd'].map((line) => (
            <div key={line} className="h-5 animate-pulse rounded-control bg-line" />
          ))}
        </div>
      )}
    </aside>
  );
}

function Line({ label, children }: { label: string; children: ReactNode }) {
  return (
    <div className="flex justify-between gap-4 border-line border-b py-2">
      <dt className="shrink-0 text-muted">{label}</dt>
      <dd className="text-end font-medium">{children}</dd>
    </div>
  );
}

/** What the driver, or later the laundry and the customer, said went wrong. */
function Issues({ order }: { order: AdminOrder }) {
  const { t, i18n } = useTranslation();
  // A delay has its own box, with the reason and what to do.
  const open = order.issues.filter(
    (issue) =>
      (issue.status === 'open' || issue.status === 'in_progress') &&
      !(issue.type === 'late' && order.lateReason),
  );
  if (open.length === 0) return null;
  return (
    <section className="mt-3 rounded-control border border-red-700 p-3 text-sm">
      <h3 className="font-semibold">{t('orders.issues.title')}</h3>
      <ul className="mt-1 space-y-1">
        {open.map((issue) => (
          <li key={issue.id}>
            {t(`orders.issues.types.${issue.type}`)}
            <span className="text-muted text-xs">
              {' '}
              · {formatDay(issue.createdAt, i18n.language as Locale)}
            </span>
          </li>
        ))}
      </ul>
    </section>
  );
}

function Facts({ order }: { order: AdminOrder }) {
  const { t, i18n } = useTranslation();
  const locale = i18n.language as Locale;
  const { lat, lng } = order.address.location;
  const price = order.price;
  return (
    <>
      <p className="mt-1 text-sm">
        <bdi>{order.customer.name}</bdi>
        {order.customer.phone ? (
          <>
            {' · '}
            <a className="underline" href={`tel:${order.customer.phone}`}>
              {formatPhone(order.customer.phone)}
            </a>
          </>
        ) : null}
      </p>
      {order.pickupCode ? (
        <p className="mt-3 flex items-center justify-between rounded-control bg-navy px-3 py-2 text-card text-sm">
          {t('orders.panel.pickupCode')}
          <span dir="ltr" className="font-bold text-amber text-xl tracking-widest">
            {order.pickupCode}
          </span>
        </p>
      ) : null}
      <dl className="mt-2 text-sm">
        <Line label={t('orders.panel.pickup')}>
          {formatDay(order.pickup.from, locale)}
          <br />
          {formatWindow(order.pickup.from, order.pickup.to, locale)}
        </Line>
        <Line label={t('orders.panel.returnBy')}>{formatDay(order.returnBy, locale)}</Line>
        <Line label={t('orders.panel.address')}>
          <a
            className="underline"
            target="_blank"
            rel="noreferrer"
            href={`https://www.google.com/maps/search/?api=1&query=${lat},${lng}`}
          >
            <bdi>{order.address.line}</bdi>
          </a>
          {order.address.driverNote ? (
            <span className="block font-normal text-muted">
              <bdi>{order.address.driverNote}</bdi>
            </span>
          ) : null}
        </Line>
        {order.driver ? (
          <Line label={t('orders.panel.driver')}>
            <bdi>{order.driver}</bdi>
          </Line>
        ) : null}
        {order.laundry ? <Line label={t('orders.panel.laundry')}>{order.laundry.name}</Line> : null}
        {order.bagLetters.length > 0 ? (
          <Line label={t('orders.panel.bags')}>
            <span dir="ltr">{order.bagLetters.join(' · ')}</span>
          </Line>
        ) : null}
        <Line
          label={
            price?.kind === 'final' ? t('orders.panel.customerPays') : t('orders.panel.customerWouldPay')
          }
        >
          {price ? formatMoney(price.total, locale) : '—'}
        </Line>
        {order.laundryCost !== null ? (
          <Line label={t('orders.panel.laundryCost')}>{formatMoney(order.laundryCost, locale)}</Line>
        ) : null}
        {order.margin !== null ? (
          <Line label={t('orders.panel.margin')}>{formatMoney(order.margin, locale)}</Line>
        ) : null}
        <Line label={t('orders.panel.payment')}>{t(`orders.payment.${order.paymentStatus}`)}</Line>
      </dl>
      {price && price.lines.length > 0 ? (
        <p className="mt-2 text-muted text-xs">
          {price.lines
            .map(
              (line) => `${i18n.language === 'ar' ? line.category.ar : line.category.fr} × ${line.quantity}`,
            )
            .join(' · ')}
        </p>
      ) : null}
    </>
  );
}
