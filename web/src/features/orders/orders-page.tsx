import { useInfiniteQuery } from '@tanstack/react-query';
import { useEffect, useState } from 'react';
import { useTranslation } from 'react-i18next';
import { useNavigate, useSearchParams } from 'react-router';
import { useListLaundries } from '@/api/generated/admin-laundries/admin-laundries';
import {
  getListAdminOrdersQueryKey,
  listAdminOrders,
  useListAdminOrders,
} from '@/api/generated/admin-orders/admin-orders';
import type { AdminOrderRow, ListAdminOrdersParams } from '@/api/generated/thiyabiAPI.schemas';
import type { ApiError } from '@/api/http';
import { can, useSession } from '@/lib/session';
import { Button, Select } from '@/ui/controls';
import { PageHeader } from '@/ui/page-header';
import { OrderPanel } from './order-panel';
import { OrdersTable } from './orders-table';
import { filters } from './status';

const isoDay = (daysFromToday: number) =>
  new Date(Date.now() + daysFromToday * 86_400_000).toISOString().slice(0, 10); // Nouakchott is UTC+0

/** "Commandes": every filter and the open order live in the address, so the page can be refreshed or sent to someone. */
export default function OrdersPage() {
  const { t } = useTranslation();
  const { data: session } = useSession();
  const navigate = useNavigate();
  const [address, setAddress] = useSearchParams();
  const open = address.get('order');
  const filter = address.get('status') ?? '';
  const asked: ListAdminOrdersParams = {
    day: address.get('day') || undefined,
    status: filters[filter as keyof typeof filters],
    laundryId: address.get('laundry') || undefined,
    q: address.get('q') || undefined,
  };

  const set = (name: string, value: string | null) =>
    setAddress(
      (before) => {
        const next = new URLSearchParams(before);
        if (value) next.set(name, value);
        else next.delete(name);
        return next;
      },
      { replace: name !== 'order' }, // the browser's back button closes the panel, not each filter
    );

  const orders = useInfiniteQuery({
    queryKey: [...getListAdminOrdersQueryKey(asked), 'pages'],
    queryFn: ({ pageParam, signal }) => listAdminOrders({ ...asked, cursor: pageParam }, { signal }),
    initialPageParam: undefined as string | undefined,
    getNextPageParam: (page) => page.nextCursor ?? undefined,
    // New bookings appear by themselves. The live stream of phase 6 takes over.
    refetchInterval: 30_000,
  });
  const rows = orders.data?.pages.flatMap((page) => page.items) ?? [];
  const laundries = useListLaundries({
    query: { enabled: can(session, 'partners.manage'), staleTime: 300_000 },
  });

  const day = asked.day;
  const title =
    day === isoDay(0)
      ? t('orders.today')
      : day === isoDay(1)
        ? t('orders.tomorrow')
        : (day ?? t('orders.all'));

  return (
    <section>
      <PageHeader title={t('sections.orders')} subtitle={t('orders.subtitle')}>
        <Search value={address.get('q') ?? ''} onChange={(q) => set('q', q)} />
      </PageHeader>
      <div className="mt-4 flex items-start gap-4">
        <div className="min-w-0 flex-1 rounded-card border border-line bg-card p-4">
          <div className="mb-3 flex flex-wrap items-center gap-2">
            <h2 className="me-auto font-semibold">{title}</h2>
            <Select label={t('orders.filters.day')} value={day ?? ''} onChange={(value) => set('day', value)}>
              <option value="">{t('orders.filters.everyDay')}</option>
              <option value={isoDay(0)}>{t('orders.today')}</option>
              <option value={isoDay(1)}>{t('orders.tomorrow')}</option>
              {day && day !== isoDay(0) && day !== isoDay(1) ? <option value={day}>{day}</option> : null}
            </Select>
            <Select
              label={t('orders.filters.status')}
              value={filter in filters ? filter : ''}
              onChange={(value) => set('status', value)}
            >
              <option value="">{t('orders.filters.everyStatus')}</option>
              {Object.keys(filters).map((key) => (
                <option key={key} value={key}>
                  {t(`orders.filters.${key}`)}
                </option>
              ))}
            </Select>
            {laundries.data ? (
              <Select
                label={t('orders.filters.laundry')}
                value={asked.laundryId ?? ''}
                onChange={(value) => set('laundry', value)}
              >
                <option value="">{t('orders.filters.everyLaundry')}</option>
                {laundries.data.map((laundry) => (
                  <option key={laundry.id} value={laundry.id}>
                    {laundry.name.fr}
                  </option>
                ))}
              </Select>
            ) : null}
            {can(session, 'orders.create') ? (
              <Button onClick={() => navigate('/orders/new')}>{t('orders.new.title')}</Button>
            ) : null}
          </div>
          <OrdersTable
            rows={rows}
            loading={orders.isPending}
            error={orders.error as ApiError | null}
            onRetry={() => void orders.refetch()}
            open={open}
            onOpen={(code) => set('order', code)}
            onMore={orders.hasNextPage ? () => void orders.fetchNextPage() : undefined}
          />
        </div>
        {open ? <OpenOrder code={open} rows={rows} onClose={() => set('order', null)} /> : null}
      </div>
    </section>
  );
}

/** The address holds the code people say aloud; the API opens an order by its id. */
function OpenOrder({ code, rows, onClose }: { code: string; rows: AdminOrderRow[]; onClose: () => void }) {
  const shown = rows.find((row) => row.code === code)?.id;
  const search = useListAdminOrders({ q: code }, { query: { enabled: !shown, staleTime: 300_000 } });
  const id = shown ?? search.data?.items.find((row) => row.code === code)?.id;
  return (
    <OrderPanel key={code} code={code} orderId={id} missing={!id && search.isFetched} onClose={onClose} />
  );
}

function Search({ value, onChange }: { value: string; onChange: (value: string) => void }) {
  const { t } = useTranslation();
  const [text, setText] = useState(value);
  // Asked once the person stops typing.
  // biome-ignore lint/correctness/useExhaustiveDependencies: only the text starts the wait
  useEffect(() => {
    if (text.trim() === value) return;
    const wait = setTimeout(() => onChange(text.trim()), 300);
    return () => clearTimeout(wait);
  }, [text]);
  return (
    <input
      type="search"
      aria-label={t('orders.search')}
      placeholder={t('orders.search')}
      value={text}
      onChange={(event) => setText(event.target.value)}
      className="w-56 rounded-control border border-line bg-card px-4 py-2.5 outline-none focus:border-navy"
    />
  );
}
