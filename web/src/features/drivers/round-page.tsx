import { useMutation, useQueryClient } from '@tanstack/react-query';
import { useState } from 'react';
import { useTranslation } from 'react-i18next';
import { Link, useNavigate, useParams } from 'react-router';
import {
  arrangeRound,
  getGetAdminRoundQueryKey,
  reorderRound,
  useGetAdminRound,
  useListDrivers,
} from '@/api/generated/admin-drivers-and-zones/admin-drivers-and-zones';
import type { Round, StopSummary } from '@/api/generated/thiyabiAPI.schemas';
import { ApiError } from '@/api/http';
import { formatMoney, formatTime, formatWindow, type Locale } from '@/lib/format';
import { useRefusal } from '@/lib/refusal';
import { Badge, type Tone } from '@/ui/badge';
import { Button, Field, RefusalText } from '@/ui/controls';
import { PageHeader } from '@/ui/page-header';
import { Loaded, Sheet } from '@/ui/states';
import { moved } from './order';

const typeTone: Record<StopSummary['type'], Tone> = {
  pickup: 'amber',
  laundry_dropoff: 'blue',
  laundry_collect: 'blue',
  delivery: 'green',
};
const movable = (stop: StopSummary) => ['pending', 'en_route', 'arrived'].includes(stop.status);

/** A driver's day: the stops in order. Dragging one, or its arrows, saves the new order at once. */
export default function RoundPage() {
  const { driverId = '', day = '' } = useParams();
  const { t, i18n } = useTranslation();
  const locale = i18n.language as Locale;
  const navigate = useNavigate();
  const queries = useQueryClient();
  const drivers = useListDrivers();
  const [dragged, setDragged] = useState<string>();
  const { refusal, fail, clear } = useRefusal();
  const key = getGetAdminRoundQueryKey(driverId, day);
  const round = useGetAdminRound(driverId, day, { query: { refetchInterval: dragged ? false : 30_000 } });

  const save = useMutation({
    mutationFn: (next: Round) =>
      reorderRound(driverId, day, { stopIds: next.stops.map((stop) => stop.id), version: next.version }),
    // The list moves under the finger; the API's answer, or the old order, follows.
    onMutate: async (next) => {
      clear();
      await queries.cancelQueries({ queryKey: key });
      const before = queries.getQueryData<Round>(key);
      queries.setQueryData(key, next);
      return before;
    },
    onSuccess: (saved) => queries.setQueryData(key, saved),
    onError: (error, _next, before) => {
      queries.setQueryData(key, before);
      fail(
        error instanceof ApiError && error.fields?.stopIds?.includes('wrong_sequence')
          ? new ApiError(error.status, 'wrong_sequence')
          : error,
      );
      void round.refetch();
    },
  });

  const arrange = useMutation({
    mutationFn: () => arrangeRound(driverId, day),
    onMutate: clear,
    onSuccess: (saved) => queries.setQueryData(key, saved),
    onError: fail,
  });

  const move = (data: Round, from: string, to: string) => {
    if (from === to || save.isPending) return;
    save.mutate({ ...data, stops: moved(data.stops, from, to) });
  };
  const driver = drivers.data?.find((one) => one.id === driverId);

  return (
    <section className="max-w-3xl">
      <PageHeader title={driver?.fullName ?? t('drivers.columns.round')} subtitle={t('rounds.subtitle')}>
        <Field
          label={t('rounds.day')}
          type="date"
          value={day}
          onChange={(event) => {
            if (event.target.value) navigate(`/rounds/${driverId}/${event.target.value}`);
          }}
        />
      </PageHeader>
      <Loaded query={round}>
        {(data) => (
          <>
            <dl className="mt-4 grid grid-cols-3 gap-3 text-center">
              {[
                ['remaining', String(data.remaining)],
                ['done', String(data.done)],
                ['cash', formatMoney(data.cashOnHand, locale)],
              ].map(([name, value]) => (
                <div key={name} className="rounded-card bg-navy p-3 text-card">
                  <dd className="font-bold text-amber text-xl">{value}</dd>
                  <dt className="text-xs">{t(`rounds.${name}`)}</dt>
                </div>
              ))}
            </dl>
            <RefusalText refusal={refusal} />
            {data.stops.some((stop) => stop.status === 'pending') ? (
              <div className="mt-4 flex flex-wrap items-center gap-3">
                <Button tone="outline" disabled={arrange.isPending} onClick={() => arrange.mutate()}>
                  {t('rounds.arrange')}
                </Button>
                <p className="text-muted text-sm">{t('rounds.arrangeHint')}</p>
              </div>
            ) : null}
            <Sheet>
              {data.stops.length === 0 ? (
                <p className="py-8 text-center text-muted">{t('rounds.empty')}</p>
              ) : (
                <ol className="space-y-2">
                  {data.stops.map((stop, i) => (
                    <StopRow
                      key={stop.id}
                      stop={stop}
                      place={i + 1}
                      dragging={dragged === stop.id}
                      onDrag={setDragged}
                      onDrop={() => {
                        if (dragged) move(data, dragged, stop.id);
                        setDragged(undefined);
                      }}
                      before={data.stops[i - 1]}
                      after={data.stops[i + 1]}
                      onMove={(to) => move(data, stop.id, to)}
                      locale={locale}
                    />
                  ))}
                </ol>
              )}
            </Sheet>
          </>
        )}
      </Loaded>
      <Link className="mt-4 inline-block text-sm underline" to="/drivers">
        {t('rounds.back')}
      </Link>
    </section>
  );
}

function StopRow({
  stop,
  place,
  dragging,
  onDrag,
  onDrop,
  before,
  after,
  onMove,
  locale,
}: {
  stop: StopSummary;
  place: number;
  dragging: boolean;
  onDrag: (id?: string) => void;
  onDrop: () => void;
  before?: StopSummary;
  after?: StopSummary;
  onMove: (to: string) => void;
  locale: Locale;
}) {
  const { t } = useTranslation();
  const open = movable(stop);
  const when = stop.expectedAt
    ? t('rounds.around', { time: formatTime(stop.expectedAt, locale) })
    : stop.from && stop.to
      ? formatWindow(stop.from, stop.to, locale)
      : stop.to
        ? t('rounds.before', { time: formatTime(stop.to, locale) })
        : undefined;
  const zone = stop.zone && (locale === 'ar' ? stop.zone.ar : stop.zone.fr);
  return (
    <li
      draggable={open}
      onDragStart={() => onDrag(stop.id)}
      onDragEnd={() => onDrag(undefined)}
      onDragOver={(event) => event.preventDefault()}
      onDrop={(event) => {
        event.preventDefault();
        onDrop();
      }}
      className={`flex items-center gap-3 rounded-control border px-3 py-2 text-sm ${
        dragging ? 'border-amber opacity-50' : 'border-line'
      } ${open ? 'cursor-grab bg-card' : 'bg-page text-muted'}`}
    >
      <span className="grid size-7 shrink-0 place-items-center rounded-full bg-navy font-semibold text-card text-xs">
        {place}
      </span>
      <div className="min-w-0 flex-1">
        <p className="font-semibold">
          <bdi>{stop.title}</bdi>
        </p>
        <p className="text-muted text-xs">
          <Link className="underline" to={`/orders?order=${stop.orderCode}`}>
            <bdi dir="ltr">{stop.orderCode}</bdi>
          </Link>
          {[zone, when, t('rounds.bags', { count: stop.bags })]
            .filter(Boolean)
            .map((part) => ` · ${part}`)
            .join('')}
        </p>
      </div>
      <div className="flex flex-wrap justify-end gap-1">
        <Badge tone={typeTone[stop.type]}>{t(`rounds.types.${stop.type}`)}</Badge>
        {stop.status === 'pending' ? null : (
          <Badge tone={stop.status === 'failed' ? 'red' : open ? 'orange' : 'green'}>
            {t(`rounds.statuses.${stop.status}`)}
          </Badge>
        )}
      </div>
      {open ? (
        <div className="flex">
          <Button
            tone="quiet"
            className="px-2"
            aria-label={t('rounds.up', { name: stop.title })}
            disabled={!before}
            onClick={() => before && onMove(before.id)}
          >
            ↑
          </Button>
          <Button
            tone="quiet"
            className="px-2"
            aria-label={t('rounds.down', { name: stop.title })}
            disabled={!after}
            onClick={() => after && onMove(after.id)}
          >
            ↓
          </Button>
        </div>
      ) : null}
    </li>
  );
}
