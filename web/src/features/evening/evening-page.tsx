import { useMutation, useQueryClient } from '@tanstack/react-query';
import { type ReactNode, useState } from 'react';
import { useTranslation } from 'react-i18next';
import { Link } from 'react-router';
import { useListDrivers } from '@/api/generated/admin-drivers-and-zones/admin-drivers-and-zones';
import { useListLaundries } from '@/api/generated/admin-laundries/admin-laundries';
import {
  getGetEveningQueryKey,
  getListAdminOrdersQueryKey,
  sendEvening,
  setEveningBooking,
  useGetEvening,
} from '@/api/generated/admin-orders/admin-orders';
import type { Evening, EveningLaundry, EveningSent } from '@/api/generated/thiyabiAPI.schemas';
import { formatDay, formatPhone, formatTime, isolate, type Locale } from '@/lib/format';
import { useIdempotency } from '@/lib/idempotency';
import { useRefusal } from '@/lib/refusal';
import { can, useSession } from '@/lib/session';
import { Badge, type Tone } from '@/ui/badge';
import { Button, RefusalText, Select } from '@/ui/controls';
import { PageHeader } from '@/ui/page-header';
import { Loaded, Sheet } from '@/ui/states';

/** "Ce soir": what to collect, what each laundry must have ready, what goes back, and who is on the road. */
export default function EveningPage() {
  const { t, i18n } = useTranslation();
  const locale = i18n.language as Locale;
  const { data: session } = useSession();
  const evening = useGetEvening({ query: { refetchInterval: 30_000 } });
  return (
    <section className="max-w-5xl">
      <PageHeader
        title={t('sections.evening')}
        subtitle={evening.data ? formatDay(`${evening.data.day}T00:00:00Z`, locale) : undefined}
      />
      <Loaded query={evening}>
        {(data) => (
          <>
            {data.planned ? null : (
              <p className="mt-4 rounded-control border border-amber bg-amber-soft px-4 py-3 text-sm">
                {t('evening.notPlanned')}{' '}
                {can(session, 'settings.manage') ? (
                  <Link className="font-semibold underline" to="/app-control/plan">
                    {t('evening.makePlan')}
                  </Link>
                ) : null}
              </p>
            )}
            <dl className="mt-4 grid grid-cols-2 gap-3 text-center sm:grid-cols-4">
              <Tile name={t('evening.booked')} value={`${data.booked} / ${data.places}`} />
              <Tile name={t('evening.toSend')} value={String(data.toSend)} />
              <Tile
                name={t('evening.collected')}
                value={`${data.toCollect.done} / ${data.toCollect.total}`}
              />
              <Tile
                name={t('evening.delivered')}
                value={`${data.toDeliver.done} / ${data.toDeliver.total}`}
              />
            </dl>
            <BookingLine evening={data} locale={locale} />
            {data.toSend > 0 ? <SendForm evening={data} /> : null}
            <Laundries evening={data} locale={locale} />
            <Drivers evening={data} locale={locale} />
          </>
        )}
      </Loaded>
    </section>
  );
}

function Tile({ name, value }: { name: string; value: string }) {
  return (
    <div className="rounded-card bg-navy p-3 text-card">
      <dd className="font-bold text-2xl text-amber">{isolate(value)}</dd>
      <dt className="text-xs">{name}</dt>
    </div>
  );
}

/** Open, full or closed, and the button for a breakdown or an evening that is already long enough. */
function BookingLine({ evening, locale }: { evening: Evening; locale: Locale }) {
  const { t } = useTranslation();
  const queries = useQueryClient();
  const { refusal, fail, clear } = useRefusal();
  const { state, closesAt, opensAt } = evening.booking;
  const change = useMutation({
    mutationFn: (open: boolean) => setEveningBooking({ open }),
    onMutate: clear,
    onSuccess: (next) => queries.setQueryData(getGetEveningQueryKey(), next),
    onError: fail,
  });
  const tone: Tone = state === 'open' ? 'green' : state === 'full' ? 'orange' : 'red';
  return (
    <Sheet>
      <div className="flex flex-wrap items-center gap-3">
        <Badge tone={tone}>{t(`evening.states.${state}`)}</Badge>
        <p className="me-auto text-sm">
          {state === 'open' && closesAt
            ? t('evening.openUntil', { time: formatTime(closesAt, locale) })
            : opensAt
              ? t('evening.opensAt', { day: formatDay(opensAt, locale), time: formatTime(opensAt, locale) })
              : t('evening.noBooking')}
        </p>
        {evening.closedByHand ? (
          <Button tone="outline" disabled={change.isPending} onClick={() => change.mutate(true)}>
            {t('evening.reopen')}
          </Button>
        ) : state === 'open' ? (
          <Button tone="outline" disabled={change.isPending} onClick={() => change.mutate(false)}>
            {t('evening.close')}
          </Button>
        ) : null}
      </div>
      <RefusalText refusal={refusal} />
    </Sheet>
  );
}

/** Every order that waits, to one laundry and one driver, in one click. */
function SendForm({ evening }: { evening: Evening }) {
  const { t, i18n } = useTranslation();
  const queries = useQueryClient();
  const idempotency = useIdempotency();
  const { refusal, fail, clear } = useRefusal();
  const laundries = useListLaundries();
  const drivers = useListDrivers();
  const [laundryId, setLaundry] = useState('');
  const [driverId, setDriver] = useState('');
  const [sent, setSent] = useState<EveningSent>();
  const send = useMutation({
    mutationFn: (acceptOverCapacity: boolean) => {
      const body = { laundryId: laundryId || null, driverId: driverId || null, acceptOverCapacity };
      return sendEvening(body, { headers: idempotency.headers({ ...body, waiting: evening.toSend }) });
    },
    onMutate: () => {
      clear();
      setSent(undefined);
    },
    onSuccess: (result) => {
      idempotency.done();
      setSent(result);
      void queries.invalidateQueries({ queryKey: getGetEveningQueryKey() });
      void queries.invalidateQueries({ queryKey: getListAdminOrdersQueryKey() });
    },
    onError: fail,
  });
  const full = sent?.notSent.some((one) => one.reason === 'laundry_over_capacity');
  return (
    <Sheet>
      <h2 className="font-semibold">{t('evening.sendTitle', { count: evening.toSend })}</h2>
      <p className="mt-1 text-muted text-sm">{t('evening.sendHint')}</p>
      {evening.planned && evening.booking.closesAt ? (
        <p className="mt-1 font-medium text-sm">
          {t('evening.waitUntil', { time: formatTime(evening.booking.closesAt, i18n.language as Locale) })}
        </p>
      ) : null}
      <div className="mt-3 grid items-end gap-3 sm:grid-cols-3">
        <Select label={t('evening.laundry')} shown value={laundryId} onChange={setLaundry}>
          <option value="">{t('evening.fromPlan')}</option>
          {laundries.data
            ?.filter((one) => one.acceptingJobs)
            .map((one) => (
              <option key={one.id} value={one.id}>
                {i18n.language === 'ar' ? one.name.ar : one.name.fr}
              </option>
            ))}
        </Select>
        <Select label={t('evening.driver')} shown value={driverId} onChange={setDriver}>
          <option value="">{t('evening.fromPlan')}</option>
          {drivers.data?.map((one) => (
            <option key={one.id} value={one.id}>
              {one.fullName}
            </option>
          ))}
        </Select>
        <Button disabled={send.isPending} onClick={() => send.mutate(false)}>
          {t('evening.send', { count: evening.toSend })}
        </Button>
      </div>
      {sent && sent.notSent.length > 0 ? (
        <div role="alert" className="mt-4 text-sm">
          <p className="font-semibold">{t('evening.notSent', { count: sent.notSent.length })}</p>
          <ul className="mt-1">
            {sent.notSent.map((one) => (
              <li key={one.orderCode}>
                <OrderLink code={one.orderCode} /> · {t(`evening.reasons.${one.reason}`)}
              </li>
            ))}
          </ul>
          {full ? (
            <Button
              tone="outline"
              className="mt-3"
              disabled={send.isPending}
              onClick={() => send.mutate(true)}
            >
              {t('evening.sendAnyway')}
            </Button>
          ) : null}
        </div>
      ) : null}
      <RefusalText refusal={refusal} />
    </Sheet>
  );
}

function OrderLink({ code }: { code: string }) {
  return (
    <Link className="font-semibold underline" to={`/orders?order=${code}`}>
      <bdi dir="ltr">{code}</bdi>
    </Link>
  );
}

const toneOf = (laundry: EveningLaundry, evening: Evening): Tone => {
  if (laundry.notReady.length === 0) return 'green';
  const now = Date.now();
  if (evening.readyBy && now > Date.parse(evening.readyBy)) return 'red';
  return evening.warnAt && now > Date.parse(evening.warnAt) ? 'orange' : 'blue';
};

function Laundries({ evening, locale }: { evening: Evening; locale: Locale }) {
  const { t } = useTranslation();
  return (
    <Block title={t('evening.laundries')} empty={evening.laundries.length === 0 && t('evening.noLaundry')}>
      {evening.laundries.map((one) => (
        <li key={one.id} className="rounded-control border border-line p-3">
          <div className="flex flex-wrap items-center gap-2">
            <p className="me-auto font-semibold">{one.name}</p>
            <Badge tone={toneOf(one, evening)}>
              {t('evening.ready', { ready: one.ready, count: one.due })}
            </Badge>
          </div>
          <p className="mt-1 text-muted text-sm">
            {t('evening.toLeave', { count: one.toLeave, bags: one.bagsToLeave })}
            {evening.readyBy
              ? ` · ${t('evening.before', { time: formatTime(evening.readyBy, locale) })}`
              : ''}
          </p>
          {one.notReady.length > 0 ? (
            <p className="mt-2 text-sm">
              {t('evening.notReady')}{' '}
              {one.notReady.map((code, i) => (
                <span key={code}>
                  {i > 0 ? ' · ' : ''}
                  <OrderLink code={code} />
                </span>
              ))}{' '}
              <a className="ms-2 font-semibold underline" href={`tel:${one.phone}`}>
                {t('evening.call')} <bdi dir="ltr">{formatPhone(one.phone)}</bdi>
              </a>
            </p>
          ) : null}
        </li>
      ))}
    </Block>
  );
}

function Drivers({ evening, locale }: { evening: Evening; locale: Locale }) {
  const { t } = useTranslation();
  return (
    <Block title={t('evening.drivers')} empty={evening.drivers.length === 0 && t('evening.noDriver')}>
      {evening.drivers.map((one) => (
        <li key={one.id} className="rounded-control border border-line p-3">
          <div className="flex flex-wrap items-center gap-2">
            <p className="me-auto font-semibold">
              <bdi>{one.name}</bdi>
            </p>
            <Badge tone={one.onDuty ? 'green' : 'orange'}>
              {t(one.onDuty ? 'evening.onDuty' : 'evening.offDuty')}
            </Badge>
          </div>
          <p className="mt-1 text-muted text-sm">
            {t('evening.stopsLeft', { count: one.left })}
            {one.lastVisit ? ` · ${t('evening.lastVisit', { time: formatTime(one.lastVisit, locale) })}` : ''}{' '}
            <Link className="ms-2 font-semibold text-navy underline" to={`/rounds/${one.id}/${evening.day}`}>
              {t('evening.seeRound')}
            </Link>
          </p>
          {one.tooLong ? (
            <p role="status" className="mt-2 font-medium text-red-700 text-sm">
              {t('evening.tooLong')}
            </p>
          ) : null}
        </li>
      ))}
    </Block>
  );
}

function Block({ title, empty, children }: { title: string; empty: string | false; children: ReactNode }) {
  return (
    <Sheet>
      <h2 className="mb-3 font-semibold">{title}</h2>
      {empty ? <p className="text-muted text-sm">{empty}</p> : <ul className="space-y-2">{children}</ul>}
    </Sheet>
  );
}
