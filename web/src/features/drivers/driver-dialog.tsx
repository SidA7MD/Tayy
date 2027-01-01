import { zodResolver } from '@hookform/resolvers/zod';
import { useMutation, useQueryClient } from '@tanstack/react-query';
import { useState } from 'react';
import { useForm } from 'react-hook-form';
import { useTranslation } from 'react-i18next';
import { z } from 'zod';
import {
  createDriver,
  getListDriversQueryKey,
  resetPin,
  updateDriver,
  useListAdminZones,
} from '@/api/generated/admin-drivers-and-zones/admin-drivers-and-zones';
import type { AdminDriver, AdminDriverInput, NewPin } from '@/api/generated/thiyabiAPI.schemas';
import { showFieldErrors, useFieldText } from '@/lib/form';
import { formatPhone } from '@/lib/format';
import { phoneDigits, phoneField, toE164 } from '@/lib/phone';
import { useRefusal } from '@/lib/refusal';
import { Button, Checkbox, Field, RefusalText } from '@/ui/controls';
import { Dialog } from '@/ui/dialog';
import { Loaded } from '@/ui/states';

const form = z.object({
  fullName: z.string().trim().min(1).max(120),
  phone: phoneField,
  vehicle: z.string().trim().min(1).max(60),
  plate: z.string().trim().max(20),
  zoneIds: z.array(z.string()),
  cashLimit: z.coerce.number<string>().int().min(0).max(1_000_000),
  blocked: z.boolean(),
});
type Values = z.input<typeof form>;

/** A driver's account. A new one gives the PIN to hand over; a lost phone or PIN is reset here. */
export function DriverDialog({
  driver,
  onClose,
  onPin,
}: {
  driver?: AdminDriver;
  onClose: () => void;
  onPin: (pin: NewPin, name: string, phone: string) => void;
}) {
  const { t, i18n } = useTranslation();
  const queries = useQueryClient();
  const zones = useListAdminZones();
  const textOf = useFieldText();
  const { refusal, fail, clear } = useRefusal();
  const [asking, setAsking] = useState(false);
  const { register, handleSubmit, setError, formState } = useForm({
    resolver: zodResolver(form),
    mode: 'onTouched',
    defaultValues: {
      fullName: driver?.fullName ?? '',
      phone: driver ? phoneDigits(driver.phone) : '',
      vehicle: driver?.vehicle ?? '',
      plate: driver?.plate ?? '',
      zoneIds: driver?.zones.map((zone) => zone.id) ?? [],
      cashLimit: String(driver?.cashLimit ?? 10_000),
      blocked: driver?.status === 'blocked',
    } satisfies Values,
  });
  const wrong = (field: keyof Values) => textOf(formState.errors[field] as { type?: unknown } | undefined);
  const read = () => queries.invalidateQueries({ queryKey: getListDriversQueryKey() });

  const submit = handleSubmit(async (data) => {
    clear();
    const body: AdminDriverInput = {
      fullName: data.fullName,
      phone: toE164(data.phone),
      vehicle: data.vehicle,
      plate: data.plate || null,
      zoneIds: data.zoneIds,
      cashLimit: data.cashLimit,
      status: data.blocked ? 'blocked' : 'active',
    };
    try {
      if (driver) {
        await updateDriver(driver.id, body);
        onClose();
      } else {
        onPin(await createDriver(body), data.fullName, body.phone);
      }
      void read();
    } catch (error) {
      fail(error);
      showFieldErrors<Values>(error, setError, { status: 'blocked' });
    }
  });

  const reset = useMutation({
    mutationFn: (id: string) => resetPin(id),
    onMutate: clear,
    onSuccess: (pin) => onPin(pin, driver?.fullName ?? '', driver?.phone ?? ''),
    onError: fail,
  });

  return (
    <Dialog title={driver?.fullName ?? t('drivers.new')} onClose={onClose}>
      <form className="mt-4 space-y-4" onSubmit={submit} noValidate>
        <Field label={t('drivers.columns.name')} error={wrong('fullName')} {...register('fullName')} />
        <Field
          label={t('drivers.columns.phone')}
          type="tel"
          dir="ltr"
          error={wrong('phone')}
          {...register('phone')}
        />
        <div className="grid grid-cols-2 gap-3">
          <Field label={t('drivers.vehicle')} error={wrong('vehicle')} {...register('vehicle')} />
          <Field label={t('drivers.plate')} dir="ltr" error={wrong('plate')} {...register('plate')} />
        </div>
        <fieldset>
          <legend className="font-medium text-sm">{t('drivers.columns.zones')}</legend>
          <Loaded query={zones}>
            {(rows) => (
              <div className="mt-1 grid gap-2 sm:grid-cols-2">
                {rows.map((zone) => (
                  <Checkbox
                    key={zone.id}
                    value={zone.id}
                    label={i18n.language === 'ar' ? zone.name.ar : zone.name.fr}
                    {...register('zoneIds')}
                  />
                ))}
              </div>
            )}
          </Loaded>
        </fieldset>
        <Field
          label={t('drivers.cashLimit')}
          type="number"
          min={0}
          error={wrong('cashLimit')}
          {...register('cashLimit')}
        />
        {driver ? <Checkbox label={t('drivers.block')} {...register('blocked')} /> : null}
        <RefusalText refusal={refusal} />
        <Button type="submit" className="w-full" disabled={formState.isSubmitting || reset.isPending}>
          {t(driver ? 'common.save' : 'drivers.create')}
        </Button>
        {driver && !asking ? (
          <Button tone="outline" className="w-full" onClick={() => setAsking(true)}>
            {t('drivers.resetPin')}
          </Button>
        ) : null}
        {driver && asking ? (
          <div role="alert" className="rounded-control border border-navy bg-amber-soft p-3 text-sm">
            <p>{t('drivers.resetWarning')}</p>
            <Button
              className="mt-2 w-full"
              disabled={reset.isPending}
              onClick={() => reset.mutate(driver.id)}
            >
              {t('drivers.resetPin')}
            </Button>
          </div>
        ) : null}
        <Button tone="quiet" className="w-full" onClick={onClose}>
          {t('common.close')}
        </Button>
      </form>
    </Dialog>
  );
}

/** Shown once: nobody can read it again, not even you. */
export function PinDialog({
  name,
  phone,
  pin,
  onClose,
}: {
  name: string;
  phone: string;
  pin: string;
  onClose: () => void;
}) {
  const { t } = useTranslation();
  return (
    <Dialog title={t('drivers.pin.title')} onClose={onClose}>
      <p className="mt-2 text-sm">
        <bdi>{name}</bdi>
      </p>
      <p className="mt-1 text-sm">
        {t('drivers.pin.signInWith')} <strong dir="ltr">{formatPhone(phone)}</strong>
      </p>
      <p
        dir="ltr"
        className="mt-3 rounded-control bg-navy py-4 text-center font-bold text-3xl text-amber tracking-[0.3em]"
      >
        {pin}
      </p>
      <p className="mt-3 text-muted text-sm">{t('drivers.pin.hint')}</p>
      <Button className="mt-4 w-full" onClick={onClose}>
        {t('drivers.pin.given')}
      </Button>
    </Dialog>
  );
}
