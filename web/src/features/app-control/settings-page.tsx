import { zodResolver } from '@hookform/resolvers/zod';
import { useQueryClient } from '@tanstack/react-query';
import { type ReactNode, useState } from 'react';
import { useForm } from 'react-hook-form';
import { useTranslation } from 'react-i18next';
import { z } from 'zod';
import {
  getGetSettingsQueryKey,
  updateSettings,
  useGetSettings,
} from '@/api/generated/admin-app-control/admin-app-control';
import type { AppSettings } from '@/api/generated/thiyabiAPI.schemas';
import { ApiError, versionOf } from '@/api/http';
import { showFieldErrors, useFieldText } from '@/lib/form';
import { phoneDigits, phoneField, toE164 } from '@/lib/phone';
import { useRefusal } from '@/lib/refusal';
import { Button, Checkbox, Field, RefusalText } from '@/ui/controls';
import { Loaded, Sheet } from '@/ui/states';
import { ControlHeader } from './tabs';

const whole = (min: number, max: number) => z.coerce.number<string>().int().min(min).max(max);
const version = z.string().regex(/^(\d{1,4}\.\d{1,4}\.\d{1,4})?$/);
const apps = ['customer', 'driver', 'laundry'] as const;
const phones = ['android', 'ios'] as const;

const form = z
  .object({
    bookingOpen: z.boolean(),
    bookingDays: whole(1, 7),
    minimumOrder: whole(0, 1_000_000),
    deliveryFee: whole(0, 10_000),
    freeDeliveryFrom: z.string().regex(/^\d{0,7}$/),
    averagePiecesPerBag: whole(1, 100),
    claimWindowHours: whole(1, 720),
    supportWhatsApp: phoneField,
    supportHours: z.string().trim().min(1).max(60),
    bankilyEnabled: z.boolean(),
    maintenance: z.boolean(),
    messageFr: z.string().max(300),
    messageAr: z.string().max(300),
    minVersion: z.record(z.string(), z.record(z.string(), version)),
  })
  // In one language only, half of the customers would read nothing.
  .refine((values) => !values.messageFr.trim() === !values.messageAr.trim(), { path: ['messageAr'] });
type Values = z.input<typeof form>;

/** Everything the owner changes without a new release of the apps. */
export default function SettingsPage() {
  // The version of the settings belongs to this very answer, so the answer is kept as it came.
  const settings = useGetSettings({ query: { structuralSharing: false, staleTime: 300_000 } });
  const [saved, setSaved] = useState(false);
  const { t } = useTranslation();
  return (
    <section className="max-w-3xl">
      <ControlHeader />
      <Loaded query={settings}>
        {(data) => (
          <SettingsForm
            // Read again after someone else's change: the form starts from what they saved.
            key={versionOf(data)}
            settings={data}
            onSaved={() => setSaved(true)}
            onEdit={() => setSaved(false)}
          />
        )}
      </Loaded>
      {saved ? (
        <p role="status" className="mt-3 font-medium">
          {t('control.saved')}
        </p>
      ) : null}
    </section>
  );
}

function SettingsForm({
  settings,
  onSaved,
  onEdit,
}: {
  settings: AppSettings;
  onSaved: () => void;
  onEdit: () => void;
}) {
  const { t } = useTranslation();
  const queries = useQueryClient();
  const textOf = useFieldText();
  const { refusal, fail, clear } = useRefusal();
  const oldest = settings.minVersion as Record<string, Record<string, string> | undefined>;
  const { register, handleSubmit, setError, formState } = useForm({
    resolver: zodResolver(form),
    mode: 'onTouched',
    defaultValues: {
      bookingOpen: settings.bookingOpen,
      bookingDays: String(settings.bookingDays),
      minimumOrder: String(settings.minimumOrder),
      deliveryFee: String(settings.deliveryFee),
      freeDeliveryFrom: settings.freeDeliveryFrom === null ? '' : String(settings.freeDeliveryFrom),
      averagePiecesPerBag: String(settings.averagePiecesPerBag),
      claimWindowHours: String(settings.claimWindowHours),
      supportWhatsApp: phoneDigits(settings.supportWhatsApp),
      supportHours: settings.supportHours,
      bankilyEnabled: settings.bankilyEnabled,
      maintenance: settings.maintenance,
      messageFr: settings.maintenanceMessage?.fr ?? '',
      messageAr: settings.maintenanceMessage?.ar ?? '',
      minVersion: Object.fromEntries(
        apps.map((app) => [
          app,
          Object.fromEntries(phones.map((phone) => [phone, oldest[app]?.[phone] ?? ''])),
        ]),
      ),
    } satisfies Values,
  });
  const wrong = (field: keyof Values) => textOf(formState.errors[field]);

  const submit = handleSubmit(async (data) => {
    clear();
    const { messageFr, messageAr, freeDeliveryFrom, minVersion, supportWhatsApp, ...same } = data;
    const body: AppSettings = {
      ...same,
      supportWhatsApp: toE164(supportWhatsApp),
      freeDeliveryFrom: freeDeliveryFrom === '' ? null : Number(freeDeliveryFrom),
      maintenanceMessage: messageFr.trim() ? { fr: messageFr.trim(), ar: messageAr.trim() } : null,
      minVersion: Object.fromEntries(
        Object.entries(minVersion)
          .map(
            ([app, byPhone]) =>
              [app, Object.fromEntries(Object.entries(byPhone).filter(([, v]) => v))] as const,
          )
          .filter(([, byPhone]) => Object.keys(byPhone).length > 0),
      ),
    };
    try {
      const next = await updateSettings(body, { headers: { 'If-Match': versionOf(settings) ?? '' } });
      queries.setQueryData(getGetSettingsQueryKey(), next);
      onSaved();
    } catch (error) {
      if (error instanceof ApiError && error.code === 'version_conflict') {
        fail(new ApiError(412, 'settings_conflict'));
        return;
      }
      fail(error);
      showFieldErrors<Values>(error, setError, { maintenanceMessage: 'messageFr' });
    }
  });

  const amount = (name: 'minimumOrder' | 'deliveryFee' | 'freeDeliveryFrom', hint?: string) => (
    <div>
      <Field label={t(`control.${name}`)} inputMode="numeric" error={wrong(name)} {...register(name)} />
      {hint ? <p className="mt-1 text-muted text-xs">{hint}</p> : null}
    </div>
  );

  return (
    <form onSubmit={submit} onChange={onEdit} noValidate>
      <Group title={t('control.booking')}>
        <Checkbox label={t('control.bookingOpen')} {...register('bookingOpen')} />
        <Field
          label={t('control.bookingDays')}
          inputMode="numeric"
          error={wrong('bookingDays')}
          {...register('bookingDays')}
        />
        {amount('minimumOrder')}
        <Field
          label={t('control.averagePiecesPerBag')}
          inputMode="numeric"
          error={wrong('averagePiecesPerBag')}
          {...register('averagePiecesPerBag')}
        />
        {amount('deliveryFee')}
        {amount('freeDeliveryFrom', t('control.freeDeliveryHint'))}
      </Group>
      <Group title={t('control.support')}>
        <Field
          label={t('control.supportWhatsApp')}
          type="tel"
          dir="ltr"
          error={wrong('supportWhatsApp')}
          {...register('supportWhatsApp')}
        />
        <Field
          label={t('control.supportHours')}
          dir="ltr"
          error={wrong('supportHours')}
          {...register('supportHours')}
        />
        <Field
          label={t('control.claimWindowHours')}
          inputMode="numeric"
          error={wrong('claimWindowHours')}
          {...register('claimWindowHours')}
        />
        <div>
          <Checkbox label={t('control.bankilyEnabled')} {...register('bankilyEnabled')} />
          {formState.errors.bankilyEnabled ? (
            <p className="mt-1 text-red-700 text-sm">{textOf(formState.errors.bankilyEnabled)}</p>
          ) : null}
        </div>
      </Group>
      <Group title={t('control.maintenanceTitle')}>
        <div className="sm:col-span-2">
          <Checkbox label={t('control.maintenance')} {...register('maintenance')} />
        </div>
        <Field
          label={t('control.messageFr')}
          dir="ltr"
          error={wrong('messageFr')}
          {...register('messageFr')}
        />
        <Field
          label={t('control.messageAr')}
          dir="rtl"
          error={wrong('messageAr')}
          {...register('messageAr')}
        />
      </Group>
      <Group title={t('control.oldest')}>
        <p className="text-muted text-sm sm:col-span-2">{t('control.oldestHint')}</p>
        {apps.flatMap((app) =>
          phones.map((phone) => (
            <Field
              key={app + phone}
              label={`${t(`control.apps.${app}`)} · ${phone === 'ios' ? 'iPhone' : 'Android'}`}
              dir="ltr"
              placeholder="0.1.0"
              error={textOf(formState.errors.minVersion?.[app]?.[phone])}
              {...register(`minVersion.${app}.${phone}`)}
            />
          )),
        )}
      </Group>
      <RefusalText refusal={refusal} />
      <div className="mt-4 flex gap-2">
        <Button type="submit" disabled={formState.isSubmitting}>
          {t('common.save')}
        </Button>
        {refusal ? (
          <Button
            tone="quiet"
            onClick={() => void queries.invalidateQueries({ queryKey: getGetSettingsQueryKey() })}
          >
            {t('control.readAgain')}
          </Button>
        ) : null}
      </div>
    </form>
  );
}

function Group({ title, children }: { title: string; children: ReactNode }) {
  return (
    <Sheet>
      <h2 className="mb-3 font-semibold">{title}</h2>
      <div className="grid gap-4 sm:grid-cols-2">{children}</div>
    </Sheet>
  );
}
