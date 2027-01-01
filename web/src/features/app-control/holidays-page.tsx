import { zodResolver } from '@hookform/resolvers/zod';
import { useQueryClient } from '@tanstack/react-query';
import { useState } from 'react';
import { useForm } from 'react-hook-form';
import { useTranslation } from 'react-i18next';
import { Link } from 'react-router';
import { z } from 'zod';
import { closeSlots } from '@/api/generated/admin-app-control/admin-app-control';
import { getListAdminSlotsQueryKey } from '@/api/generated/admin-orders/admin-orders';
import type { AdminOrderRow } from '@/api/generated/thiyabiAPI.schemas';
import { showFieldErrors, useFieldText } from '@/lib/form';
import { useRefusal } from '@/lib/refusal';
import { Button, Field, RefusalText } from '@/ui/controls';
import { Sheet } from '@/ui/states';
import { ControlHeader } from './tabs';

const day = z.string().regex(/^\d{4}-\d\d-\d\d$/);
const form = z
  .object({ first: day, last: day, reason: z.string().trim().min(1).max(200) })
  .refine((values) => values.last >= values.first, { path: ['last'] });
type Values = z.input<typeof form>;

/** Holidays: no pickup on these days. The bookings already made in them are listed, because those customers need a call. */
export default function HolidaysPage() {
  const { t } = useTranslation();
  const queries = useQueryClient();
  const textOf = useFieldText();
  const { refusal, fail, clear } = useRefusal();
  const [touched, setTouched] = useState<AdminOrderRow[]>();
  const { register, handleSubmit, setError, reset, formState } = useForm({
    resolver: zodResolver(form),
    mode: 'onTouched',
    defaultValues: { first: '', last: '', reason: '' } satisfies Values,
  });
  const wrong = (field: keyof Values) => textOf(formState.errors[field]);

  const submit = handleSubmit(async ({ first, last, reason }) => {
    clear();
    setTouched(undefined);
    const end = new Date(Date.parse(`${last}T00:00:00Z`) + 86_400_000); // the last day is closed until midnight
    try {
      setTouched(await closeSlots({ from: `${first}T00:00:00Z`, to: end.toISOString(), reason }));
      void queries.invalidateQueries({ queryKey: getListAdminSlotsQueryKey() });
      reset();
    } catch (error) {
      fail(error);
      showFieldErrors<Values>(error, setError, { from: 'first', to: 'last' });
    }
  });

  return (
    <section className="max-w-3xl">
      <ControlHeader />
      <Sheet>
        <p className="mb-3 text-muted text-sm">{t('control.holidays.hint')}</p>
        <form className="grid gap-4 sm:grid-cols-2" onSubmit={submit} noValidate>
          <Field
            label={t('control.holidays.first')}
            type="date"
            error={wrong('first')}
            {...register('first')}
          />
          <Field label={t('control.holidays.last')} type="date" error={wrong('last')} {...register('last')} />
          <div className="sm:col-span-2">
            <Field label={t('control.holidays.reason')} error={wrong('reason')} {...register('reason')} />
            <RefusalText refusal={refusal} />
            <Button type="submit" className="mt-4" disabled={formState.isSubmitting}>
              {t('control.holidays.close')}
            </Button>
          </div>
        </form>
      </Sheet>
      {touched ? (
        <Sheet>
          <h2 role="status" className="font-semibold">
            {touched.length === 0
              ? t('control.holidays.nobody')
              : t('control.holidays.call', { count: touched.length })}
          </h2>
          <ul className="mt-2 divide-y divide-line text-sm">
            {touched.map((order) => (
              <li key={order.id} className="py-2">
                <Link className="font-semibold underline" dir="ltr" to={`/orders?order=${order.code}`}>
                  {order.code}
                </Link>{' '}
                · <bdi>{order.customer}</bdi>
              </li>
            ))}
          </ul>
        </Sheet>
      ) : null}
    </section>
  );
}
