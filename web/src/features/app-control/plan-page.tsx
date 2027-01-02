import { zodResolver } from '@hookform/resolvers/zod';
import { useQueryClient } from '@tanstack/react-query';
import { type ReactNode, useState } from 'react';
import { useForm, useWatch } from 'react-hook-form';
import { useTranslation } from 'react-i18next';
import { z } from 'zod';
import {
  getGetEveningPlanQueryKey,
  getGetSettingsQueryKey,
  saveEveningPlan,
  useGetEveningPlan,
} from '@/api/generated/admin-app-control/admin-app-control';
import { useListDrivers } from '@/api/generated/admin-drivers-and-zones/admin-drivers-and-zones';
import { useListLaundries } from '@/api/generated/admin-laundries/admin-laundries';
import { getGetEveningQueryKey, getListAdminSlotsQueryKey } from '@/api/generated/admin-orders/admin-orders';
import type { EveningPlan } from '@/api/generated/thiyabiAPI.schemas';
import { showFieldErrors, useFieldText } from '@/lib/form';
import { formatWeekday, type Locale } from '@/lib/format';
import { useRefusal } from '@/lib/refusal';
import { Button, Checkbox, Field, RefusalText, Select } from '@/ui/controls';
import { Loaded, Sheet } from '@/ui/states';
import { ControlHeader } from './tabs';

const week = ['1', '2', '3', '4', '5', '6', '0']; // Monday first; the API counts from Sunday
const hour = z.string().regex(/^([01]\d|2[0-3]):[0-5]\d$/);
const whole = (min: number, max: number) => z.coerce.number<string>().int().min(min).max(max);

const form = z
  .object({
    bookFrom: hour,
    bookUntil: hour,
    places: whole(1, 1000),
    collectFrom: hour,
    collectUntil: hour,
    readyBy: hour,
    warnAt: hour,
    deliverFrom: hour,
    deliverUntil: hour,
    minutesPerVisit: whole(3, 60),
    weekdays: z.array(z.string()).min(1),
    laundryId: z.string(),
    driverId: z.string(),
    autoSend: z.boolean(),
  })
  .refine((v) => v.bookUntil > v.bookFrom, { path: ['bookUntil'] })
  .refine((v) => v.collectFrom >= v.bookUntil, { path: ['collectFrom'] })
  .refine((v) => v.collectUntil > v.collectFrom, { path: ['collectUntil'] })
  .refine((v) => v.deliverFrom >= v.collectFrom, { path: ['deliverFrom'] })
  .refine((v) => v.deliverUntil > v.deliverFrom && v.deliverUntil > v.collectUntil, {
    path: ['deliverUntil'],
  })
  .refine((v) => v.readyBy <= v.deliverFrom, { path: ['readyBy'] })
  .refine((v) => v.warnAt < v.readyBy, { path: ['warnAt'] });
type Values = z.input<typeof form>;

const minutesOf = (time: string) => Number(time.slice(0, 2)) * 60 + Number(time.slice(3, 5));
/** How many doors fit between two hours. Null while something is being typed. */
export const visitsIn = (from: string, until: string, minutes: string) => {
  const visits = Math.floor((minutesOf(until) - minutesOf(from)) / Number(minutes));
  return Number.isFinite(visits) && visits >= 0 ? visits : null;
};

/** The day of work on one page: when customers book, when the driver collects, when the laundry is ready, when he delivers. */
export default function PlanPage() {
  const { t } = useTranslation();
  const plan = useGetEveningPlan({ query: { staleTime: 300_000 } });
  const [saved, setSaved] = useState(false);
  return (
    <section className="max-w-3xl">
      <ControlHeader />
      <Loaded query={plan}>
        {(data) => <PlanForm plan={data} onSaved={() => setSaved(true)} onEdit={() => setSaved(false)} />}
      </Loaded>
      {saved ? (
        <p role="status" className="mt-3 font-medium">
          {t('control.plan.saved')}
        </p>
      ) : null}
    </section>
  );
}

function PlanForm({ plan, onSaved, onEdit }: { plan: EveningPlan; onSaved: () => void; onEdit: () => void }) {
  const { t, i18n } = useTranslation();
  const locale = i18n.language as Locale;
  const queries = useQueryClient();
  const textOf = useFieldText();
  const { refusal, fail, clear } = useRefusal();
  const laundries = useListLaundries();
  const drivers = useListDrivers();
  const { register, handleSubmit, setError, setValue, control, formState } = useForm({
    resolver: zodResolver(form),
    mode: 'onTouched',
    defaultValues: {
      ...plan,
      places: String(plan.places),
      minutesPerVisit: String(plan.minutesPerVisit),
      weekdays: plan.weekdays.map(String),
      laundryId: plan.laundryId ?? '',
      driverId: plan.driverId ?? '',
    } satisfies Values,
  });
  const now = useWatch({ control }) as Values;
  const wrong = (field: keyof Values) => textOf(formState.errors[field]);
  const visits = visitsIn(now.collectFrom, now.collectUntil, now.minutesPerVisit);

  const submit = handleSubmit(async ({ weekdays, laundryId, driverId, ...same }) => {
    clear();
    try {
      const next = await saveEveningPlan({
        ...same,
        weekdays: weekdays.map(Number),
        laundryId: laundryId || null,
        driverId: driverId || null,
      });
      queries.setQueryData(getGetEveningPlanQueryKey(), next);
      for (const key of [getGetEveningQueryKey(), getListAdminSlotsQueryKey(), getGetSettingsQueryKey()])
        void queries.invalidateQueries({ queryKey: key });
      onSaved();
    } catch (error) {
      fail(error);
      showFieldErrors<Values>(error, setError);
    }
  });

  const time = (
    name:
      | 'bookFrom'
      | 'bookUntil'
      | 'collectFrom'
      | 'collectUntil'
      | 'readyBy'
      | 'warnAt'
      | 'deliverFrom'
      | 'deliverUntil',
  ) => <Field label={t(`control.plan.${name}`)} type="time" error={wrong(name)} {...register(name)} />;
  const number = (name: 'places' | 'minutesPerVisit') => (
    <Field label={t(`control.plan.${name}`)} inputMode="numeric" error={wrong(name)} {...register(name)} />
  );

  return (
    <form onSubmit={submit} onChange={onEdit} noValidate>
      {plan.active ? null : (
        <p className="mt-4 rounded-control border border-amber bg-amber-soft px-4 py-3 font-medium text-sm">
          {t('control.plan.notYet')}
        </p>
      )}
      <Step number={1} title={t('control.plan.booking')}>
        {time('bookFrom')}
        {time('bookUntil')}
        {number('places')}
        <p className="self-end pb-3 text-muted text-sm">
          {visits === null ? null : t('control.plan.visits', { count: visits })}
        </p>
        {visits !== null && Number(now.places) > visits ? (
          <p role="status" className="font-medium text-orange-800 text-sm sm:col-span-2">
            {t('control.plan.tooMany', { count: visits })}
          </p>
        ) : null}
      </Step>
      <Step number={2} title={t('control.plan.collect')}>
        {time('collectFrom')}
        {time('collectUntil')}
        {number('minutesPerVisit')}
        <Select
          label={t('control.plan.driver')}
          shown
          value={now.driverId}
          error={wrong('driverId')}
          onChange={(value) => {
            setValue('driverId', value);
            onEdit();
          }}
        >
          <option value="">{t('control.plan.anyDriver')}</option>
          {drivers.data?.map((driver) => (
            <option key={driver.id} value={driver.id}>
              {driver.fullName}
            </option>
          ))}
        </Select>
      </Step>
      <Step number={3} title={t('control.plan.laundry')}>
        <Select
          label={t('control.plan.mainLaundry')}
          shown
          value={now.laundryId}
          error={wrong('laundryId')}
          onChange={(value) => {
            setValue('laundryId', value);
            onEdit();
          }}
        >
          <option value="">{t('control.plan.anyLaundry')}</option>
          {laundries.data?.map((laundry) => (
            <option key={laundry.id} value={laundry.id}>
              {locale === 'ar' ? laundry.name.ar : laundry.name.fr}
            </option>
          ))}
        </Select>
        <p className="self-end pb-3 text-muted text-sm">{t('control.plan.mainLaundryHint')}</p>
        {time('readyBy')}
        {time('warnAt')}
        <div className="sm:col-span-2">
          <Checkbox label={t('control.plan.autoSend')} {...register('autoSend')} />
        </div>
      </Step>
      <Step number={4} title={t('control.plan.deliver')}>
        {time('deliverFrom')}
        {time('deliverUntil')}
        <p className="text-muted text-sm sm:col-span-2">{t('control.plan.midnight')}</p>
      </Step>
      <Step number={5} title={t('control.plan.days')}>
        <div className="flex flex-wrap gap-2 sm:col-span-2">
          {week.map((day) => (
            <Checkbox
              key={day}
              label={formatWeekday(Number(day), locale)}
              value={day}
              {...register('weekdays')}
            />
          ))}
        </div>
        {formState.errors.weekdays ? (
          <p className="text-red-700 text-sm sm:col-span-2">{t('control.plan.oneDay')}</p>
        ) : null}
        <p className="text-muted text-sm sm:col-span-2">{t('control.plan.daysHint')}</p>
      </Step>
      <RefusalText refusal={refusal} />
      <Button type="submit" className="mt-4" disabled={formState.isSubmitting}>
        {t('common.save')}
      </Button>
    </form>
  );
}

function Step({ number, title, children }: { number: number; title: string; children: ReactNode }) {
  return (
    <Sheet>
      <h2 className="mb-3 flex items-center gap-2 font-semibold">
        <span className="grid size-6 place-items-center rounded-full bg-amber text-xs">{number}</span>
        {title}
      </h2>
      <div className="grid gap-4 sm:grid-cols-2">{children}</div>
    </Sheet>
  );
}
