import { zodResolver } from '@hookform/resolvers/zod';
import { useQueryClient } from '@tanstack/react-query';
import { useState } from 'react';
import { useForm } from 'react-hook-form';
import { useTranslation } from 'react-i18next';
import { z } from 'zod';
import {
  getListSlotTemplatesQueryKey,
  saveSlotTemplate,
  useListSlotTemplates,
} from '@/api/generated/admin-app-control/admin-app-control';
import type { SlotTemplate } from '@/api/generated/thiyabiAPI.schemas';
import { showFieldErrors, useFieldText } from '@/lib/form';
import { formatWeekday, isolate, type Locale } from '@/lib/format';
import { useRefusal } from '@/lib/refusal';
import { Button, Checkbox, Field, RefusalText } from '@/ui/controls';
import { Dialog } from '@/ui/dialog';
import { Loaded, Sheet, Table } from '@/ui/states';
import { ControlHeader } from './tabs';

const week = [1, 2, 3, 4, 5, 6, 0]; // Monday first; the API counts from Sunday

/** The weekly windows: one line per hour, one column per day. */
export default function WindowsPage() {
  const { t, i18n } = useTranslation();
  const locale = i18n.language as Locale;
  const templates = useListSlotTemplates();
  const [open, setOpen] = useState<SlotTemplate>();
  return (
    <section>
      <ControlHeader />
      <Sheet>
        <p className="mb-3 text-muted text-sm">{t('control.windows.hint')}</p>
        <Loaded query={templates}>
          {(all) => {
            const hours = [...new Set(all.map((one) => one.from))].sort();
            return (
              <Table columns={[t('control.windows.hour'), ...week.map((day) => formatWeekday(day, locale))]}>
                {hours.map((hour) => (
                  <tr key={hour} className="border-line border-b">
                    <th scope="row" className="py-2 pe-3 text-start font-semibold">
                      {isolate(hour)}
                    </th>
                    {week.map((day) => {
                      const one = all.find((window) => window.weekday === day && window.from === hour);
                      return (
                        <td key={day} className="py-2 pe-2">
                          {one ? (
                            <button
                              type="button"
                              aria-label={`${formatWeekday(day, locale)} ${hour}`}
                              onClick={() => setOpen(one)}
                              className={`w-full rounded-control border px-2 py-2 text-start ${
                                one.isActive
                                  ? 'border-line bg-page hover:border-navy'
                                  : 'border-line text-muted line-through'
                              }`}
                            >
                              {t('control.windows.places', { count: one.capacity })}
                            </button>
                          ) : (
                            '—'
                          )}
                        </td>
                      );
                    })}
                  </tr>
                ))}
              </Table>
            );
          }}
        </Loaded>
      </Sheet>
      {open && templates.data ? (
        <WindowDialog
          key={open.id}
          window={open}
          sameHour={templates.data.filter((one) => one.from === open.from && one.id !== open.id)}
          onClose={() => setOpen(undefined)}
        />
      ) : null}
    </section>
  );
}

const hour = z.string().regex(/^([01]\d|2[0-3]):[0-5]\d$/);
const form = z
  .object({
    from: hour,
    to: hour,
    capacity: z.coerce.number<string>().int().min(0).max(1000),
    cutoffMinutes: z.coerce.number<string>().int().min(0).max(1440),
    returnDays: z.coerce.number<string>().int().min(0).max(7),
    returnBy: hour,
    laundryReadyBy: hour,
    isActive: z.boolean(),
    everyDay: z.boolean(),
  })
  .refine((v) => v.to > v.from, { path: ['to'] })
  .refine((v) => v.laundryReadyBy <= v.returnBy, { path: ['laundryReadyBy'] });
type Values = z.input<typeof form>;

function WindowDialog({
  window,
  sameHour,
  onClose,
}: {
  window: SlotTemplate;
  sameHour: SlotTemplate[];
  onClose: () => void;
}) {
  const { t, i18n } = useTranslation();
  const locale = i18n.language as Locale;
  const queries = useQueryClient();
  const textOf = useFieldText();
  const { refusal, fail, clear } = useRefusal();
  const [stoppedAt, setStoppedAt] = useState<number>();
  const { register, handleSubmit, setError, formState } = useForm({
    resolver: zodResolver(form),
    mode: 'onTouched',
    defaultValues: {
      from: window.from,
      to: window.to,
      capacity: String(window.capacity),
      cutoffMinutes: String(window.cutoffMinutes),
      returnDays: String(window.returnDays),
      returnBy: window.returnBy,
      laundryReadyBy: window.laundryReadyBy,
      isActive: window.isActive,
      everyDay: false,
    } satisfies Values,
  });
  const wrong = (field: keyof Values) => textOf(formState.errors[field]);

  const submit = handleSubmit(async ({ everyDay, ...values }) => {
    clear();
    setStoppedAt(undefined);
    // One day after the other: if one is refused, the days before it are saved and the message names the day.
    for (const one of everyDay ? [window, ...sameHour] : [window]) {
      try {
        await saveSlotTemplate(one.id, { ...values, id: one.id, weekday: one.weekday });
      } catch (error) {
        if (everyDay) setStoppedAt(one.weekday);
        fail(error);
        showFieldErrors<Values>(error, setError);
        void queries.invalidateQueries({ queryKey: getListSlotTemplatesQueryKey() });
        return;
      }
    }
    await queries.invalidateQueries({ queryKey: getListSlotTemplatesQueryKey() });
    onClose();
  });

  return (
    <Dialog
      title={`${formatWeekday(window.weekday, locale)} ${isolate(`${window.from} – ${window.to}`)}`}
      onClose={onClose}
    >
      <form className="mt-4 grid grid-cols-2 gap-4" onSubmit={submit} noValidate>
        <Field label={t('control.windows.from')} type="time" error={wrong('from')} {...register('from')} />
        <Field label={t('control.windows.to')} type="time" error={wrong('to')} {...register('to')} />
        <Field
          label={t('control.windows.capacity')}
          inputMode="numeric"
          error={wrong('capacity')}
          {...register('capacity')}
        />
        <Field
          label={t('control.windows.cutoff')}
          inputMode="numeric"
          error={wrong('cutoffMinutes')}
          {...register('cutoffMinutes')}
        />
        <Field
          label={t('control.windows.returnDays')}
          inputMode="numeric"
          error={wrong('returnDays')}
          {...register('returnDays')}
        />
        <Field
          label={t('control.windows.returnBy')}
          type="time"
          error={wrong('returnBy')}
          {...register('returnBy')}
        />
        <Field
          label={t('control.windows.laundryReadyBy')}
          type="time"
          error={wrong('laundryReadyBy')}
          {...register('laundryReadyBy')}
        />
        <div className="col-span-2 space-y-2">
          <Checkbox label={t('control.windows.isActive')} {...register('isActive')} />
          {sameHour.length > 0 ? (
            <Checkbox label={t('control.windows.everyDay')} {...register('everyDay')} />
          ) : null}
          <p className="text-muted text-xs">{t('control.windows.booked')}</p>
          {stoppedAt === undefined ? null : (
            <p className="font-medium text-red-800 text-sm">
              {t('control.windows.stoppedAt', { day: formatWeekday(stoppedAt, locale) })}
            </p>
          )}
          <RefusalText refusal={refusal} />
          <Button type="submit" className="w-full" disabled={formState.isSubmitting}>
            {t('common.save')}
          </Button>
          <Button tone="quiet" className="w-full" onClick={onClose}>
            {t('common.close')}
          </Button>
        </div>
      </form>
    </Dialog>
  );
}
