import { useMutation } from '@tanstack/react-query';
import { useState } from 'react';
import { useTranslation } from 'react-i18next';
import { planDelivery, useGetDispatchOptions } from '@/api/generated/admin-orders/admin-orders';
import type { AdminOrder } from '@/api/generated/thiyabiAPI.schemas';
import { today } from '@/lib/format';
import { useIdempotency } from '@/lib/idempotency';
import { useRefusal } from '@/lib/refusal';
import { Button, Field, RefusalText, Select } from '@/ui/controls';

/** A ready order plans its own way back with the same driver. This chooses another driver, or another day. */
export function WayBackForm({
  order,
  onChanged,
}: {
  order: AdminOrder;
  onChanged: (order: AdminOrder) => void;
}) {
  const { t } = useTranslation();
  const options = useGetDispatchOptions(order.id);
  const idempotency = useIdempotency();
  const { refusal, fail, clear } = useRefusal();
  const [chosen, setChosen] = useState<string>();
  const [day, setDay] = useState(() => [order.returnBy.slice(0, 10), today()].sort()[1] ?? '');
  const drivers = options.data?.drivers ?? [];
  const driverId =
    chosen ?? drivers.find((driver) => driver.name === order.driver)?.id ?? drivers[0]?.id ?? '';

  const plan = useMutation({
    mutationFn: () => {
      const body = { driverId, day };
      return planDelivery(order.id, body, { headers: idempotency.headers(body) });
    },
    onMutate: clear,
    onSuccess: (next) => {
      idempotency.done();
      onChanged(next);
    },
    onError: fail,
  });

  return (
    <fieldset className="mt-4 space-y-3">
      <legend className="font-semibold text-sm">{t('orders.wayBack.title')}</legend>
      <Select label={t('orders.panel.driver')} shown value={driverId} onChange={setChosen}>
        {drivers.map((driver) => (
          <option key={driver.id} value={driver.id}>
            {driver.onDuty ? driver.name : `${driver.name} · ${t('orders.panel.offDuty')}`}
          </option>
        ))}
      </Select>
      <Field
        label={t('orders.wayBack.day')}
        type="date"
        min={today()}
        value={day}
        onChange={(event) => setDay(event.target.value)}
      />
      <Button className="w-full" disabled={plan.isPending || !driverId || !day} onClick={() => plan.mutate()}>
        {t('orders.wayBack.plan')}
      </Button>
      <RefusalText refusal={refusal} />
    </fieldset>
  );
}
