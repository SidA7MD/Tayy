import { useMutation } from '@tanstack/react-query';
import { type ReactNode, useState } from 'react';
import { useTranslation } from 'react-i18next';
import { dispatchOrder, useGetDispatchOptions } from '@/api/generated/admin-orders/admin-orders';
import type { AdminOrder } from '@/api/generated/thiyabiAPI.schemas';
import { ApiError } from '@/api/http';
import { formatDay, formatNumber, isolate, type Locale } from '@/lib/format';
import { useIdempotency } from '@/lib/idempotency';
import { useRefusal } from '@/lib/refusal';
import { Button, Problem, RefusalText } from '@/ui/controls';

/** "Choisir la laverie": the best laundry and driver are chosen already, so sending takes one click, or three. */
export function DispatchForm({
  order,
  onChanged,
  onStale,
}: {
  order: AdminOrder;
  onChanged: (order: AdminOrder) => void;
  onStale: () => void;
}) {
  const { t, i18n } = useTranslation();
  const options = useGetDispatchOptions(order.id);
  const idempotency = useIdempotency();
  const { refusal, fail, clear } = useRefusal();
  const [chosenLaundry, setLaundry] = useState<string>();
  const [chosenDriver, setDriver] = useState<string>();
  const [full, setFull] = useState(false);

  const laundryId =
    chosenLaundry ?? order.laundry?.id ?? options.data?.laundries.find((l) => l.acceptingJobs)?.id;
  const driverId =
    chosenDriver ??
    options.data?.drivers.find((driver) => driver.name === order.driver)?.id ??
    options.data?.drivers[0]?.id;
  const laundry = options.data?.laundries.find((one) => one.id === laundryId);

  const send = useMutation({
    mutationFn: (acceptOverCapacity: boolean) => {
      const body = { laundryId: laundryId ?? '', driverId: driverId ?? '', acceptOverCapacity };
      return dispatchOrder(order.id, body, {
        headers: { ...idempotency.headers({ ...body, version: order.version }), 'If-Match': order.version },
      });
    },
    onMutate: clear,
    onSuccess: (next) => {
      idempotency.done();
      setFull(false);
      onChanged(next);
    },
    onError: (error) => {
      const code = error instanceof ApiError ? error.code : '';
      setFull(code === 'laundry_over_capacity');
      if (code === 'laundry_over_capacity') return; // a question, not an error
      if (code === 'version_conflict') onStale();
      if (code === 'laundry_paused' || code === 'driver_blocked') void options.refetch();
      fail(error);
    },
  });

  if (options.error) {
    return (
      <Problem
        message={t('errors.unknown')}
        traceId={options.error.traceId}
        onRetry={() => void options.refetch()}
      />
    );
  }
  if (!options.data) return <div className="mt-4 h-32 animate-pulse rounded-control bg-line" />;

  return (
    <div className="mt-4">
      <Choices title={t('orders.panel.chooseLaundry')}>
        {options.data.laundries.map((one) => (
          <Choice
            key={one.id}
            name="laundry"
            checked={one.id === laundryId}
            disabled={!one.acceptingJobs}
            onChange={() => {
              setLaundry(one.id);
              setFull(false);
            }}
            label={one.name}
            second={
              one.acceptingJobs
                ? isolate(`${formatNumber(one.load)} / ${formatNumber(one.capacity)}`)
                : t('orders.panel.paused')
            }
          />
        ))}
      </Choices>
      <Choices title={t('orders.panel.chooseDriver')}>
        {options.data.drivers.map((one) => (
          <Choice
            key={one.id}
            name="driver"
            checked={one.id === driverId}
            onChange={() => setDriver(one.id)}
            label={one.name}
            second={[
              t('orders.panel.stops', { count: one.stopsThatDay }),
              one.onDuty ? null : t('orders.panel.offDuty'),
              one.servesZone ? null : t('orders.panel.otherZone'),
            ]
              .filter(Boolean)
              .join(' · ')}
          />
        ))}
      </Choices>
      {order.status !== 'picked_up' &&
      order.pickup.from.slice(0, 10) > new Date().toISOString().slice(0, 10) ? (
        <p className="mt-3 rounded-control bg-page p-3 text-sm">
          {t('orders.panel.anotherDay', { day: formatDay(order.pickup.from, i18n.language as Locale) })}
        </p>
      ) : null}
      {full && laundry ? (
        <div role="alert" className="mt-3 rounded-control border border-navy bg-amber-soft p-3 text-sm">
          <p>
            {t('orders.panel.overCapacity', {
              name: laundry.name,
              load: laundry.load,
              capacity: laundry.capacity,
              count: options.data.piecesExpected,
            })}
          </p>
          <Button className="mt-2 w-full" disabled={send.isPending} onClick={() => send.mutate(true)}>
            {t('orders.panel.sendAnyway')}
          </Button>
        </div>
      ) : (
        <Button
          className="mt-3 w-full"
          disabled={send.isPending || !laundryId || !driverId}
          onClick={() => send.mutate(false)}
        >
          {order.laundry ? t('orders.panel.changeDispatch') : t('orders.panel.sendToLaundry')}
        </Button>
      )}
      <RefusalText refusal={refusal} />
    </div>
  );
}

function Choices({ title, children }: { title: string; children: ReactNode }) {
  return (
    <fieldset className="mt-3 space-y-2">
      <legend className="mb-2 font-semibold text-sm">{title}</legend>
      {children}
    </fieldset>
  );
}

function Choice({
  name,
  label,
  second,
  checked,
  disabled = false,
  onChange,
}: {
  name: string;
  label: string;
  second: string;
  checked: boolean;
  disabled?: boolean;
  onChange: () => void;
}) {
  return (
    <label
      className={`flex items-center justify-between gap-3 rounded-control border px-3 py-2.5 text-sm has-focus-visible:outline-2 ${
        checked ? 'border-navy bg-amber-soft' : 'border-line'
      } ${disabled ? 'opacity-60' : 'cursor-pointer'}`}
    >
      <input
        type="radio"
        name={name}
        className="sr-only"
        checked={checked}
        disabled={disabled}
        onChange={onChange}
      />
      <bdi className="font-medium">{label}</bdi>
      <span className="text-end text-muted">{second}</span>
    </label>
  );
}
