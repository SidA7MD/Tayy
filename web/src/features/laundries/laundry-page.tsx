import { zodResolver } from '@hookform/resolvers/zod';
import { useQueryClient } from '@tanstack/react-query';
import { useForm, useWatch } from 'react-hook-form';
import { useTranslation } from 'react-i18next';
import { useNavigate, useParams } from 'react-router';
import { z } from 'zod';
import {
  createLaundry,
  getGetAdminLaundryQueryKey,
  getListLaundriesQueryKey,
  updateLaundry,
  useGetAdminLaundry,
} from '@/api/generated/admin-laundries/admin-laundries';
import type { AdminLaundry, AdminLaundryInput } from '@/api/generated/thiyabiAPI.schemas';
import { showFieldErrors, useFieldText } from '@/lib/form';
import { formatMoney, type Locale } from '@/lib/format';
import { isPhone, optionalPhoneField, phoneDigits, phoneField, toE164 } from '@/lib/phone';
import { positionOf } from '@/lib/position';
import { useRefusal } from '@/lib/refusal';
import { Button, Field, RefusalText, Select } from '@/ui/controls';
import { PageHeader } from '@/ui/page-header';
import { Loaded, Sheet } from '@/ui/states';
import { SignIns } from './sign-ins';

const form = z.object({
  nameFr: z.string().trim().min(1).max(60),
  nameAr: z.string().trim().min(1).max(60),
  phone: phoneField,
  payoutPhone: optionalPhoneField,
  addressLine: z.string().trim().min(1).max(200),
  position: z.string().refine((text) => positionOf(text) !== undefined),
  dailyCapacity: z.coerce.number<string>().int().min(1).max(10_000),
  contractSignedOn: z.string(),
  status: z.enum(['active', 'paused', 'ended']),
});
type Values = z.input<typeof form>;

/** One partner: its contract, where it is, how much it washes, and where its money goes. */
export default function LaundryPage() {
  const { laundryId } = useParams();
  const laundry = useGetAdminLaundry(laundryId ?? '', { query: { enabled: !!laundryId } });
  if (!laundryId) return <LaundryForm />;
  return (
    <Loaded query={laundry}>
      {(data) => (
        <>
          <LaundryForm key={data.id} laundry={data} />
          <div className="max-w-3xl">
            <SignIns laundry={data} />
          </div>
        </>
      )}
    </Loaded>
  );
}

function LaundryForm({ laundry }: { laundry?: AdminLaundry }) {
  const { t, i18n } = useTranslation();
  const navigate = useNavigate();
  const queries = useQueryClient();
  const textOf = useFieldText();
  const { refusal, fail, clear } = useRefusal();
  const { register, handleSubmit, setError, setValue, control, formState } = useForm({
    resolver: zodResolver(form),
    mode: 'onTouched',
    defaultValues: {
      nameFr: laundry?.name.fr ?? '',
      nameAr: laundry?.name.ar ?? '',
      phone: laundry ? phoneDigits(laundry.phone) : '',
      payoutPhone: laundry?.payoutPhone ? phoneDigits(laundry.payoutPhone) : '',
      addressLine: laundry?.addressLine ?? '',
      position: laundry ? `${laundry.location.lat.toFixed(6)}, ${laundry.location.lng.toFixed(6)}` : '',
      dailyCapacity: laundry ? String(laundry.dailyCapacity) : '',
      contractSignedOn: laundry?.contractSignedOn ?? '',
      status: laundry?.status ?? 'active',
    } satisfies Values,
  });
  const values = useWatch({ control });
  const pin = positionOf(values.position ?? '');
  const wrong = (field: keyof Values) => textOf(formState.errors[field]);

  const submit = handleSubmit(async (data) => {
    clear();
    const location = positionOf(data.position);
    if (!location) return;
    const body: AdminLaundryInput = {
      name: { fr: data.nameFr, ar: data.nameAr },
      phone: toE164(data.phone),
      addressLine: data.addressLine,
      location,
      dailyCapacity: data.dailyCapacity,
      contractSignedOn: data.contractSignedOn || null,
      payoutPhone: isPhone(data.payoutPhone) ? toE164(data.payoutPhone) : null,
      status: data.status,
    };
    try {
      const saved = laundry ? await updateLaundry(laundry.id, body) : await createLaundry(body);
      queries.setQueryData(getGetAdminLaundryQueryKey(saved.id), saved);
      void queries.invalidateQueries({ queryKey: getListLaundriesQueryKey() });
      navigate('/laundries');
    } catch (error) {
      fail(error);
      showFieldErrors<Values>(error, setError, { name: 'nameFr', location: 'position' });
    }
  });

  return (
    <section className="max-w-3xl">
      <PageHeader
        title={laundry ? (i18n.language === 'ar' ? laundry.name.ar : laundry.name.fr) : t('laundries.new')}
        subtitle={
          laundry
            ? t('laundries.owed', { amount: formatMoney(laundry.owed, i18n.language as Locale) })
            : t('laundries.newHint')
        }
      />
      <Sheet>
        <form className="grid gap-4 sm:grid-cols-2" onSubmit={submit} noValidate>
          <Field label={t('common.nameFr')} dir="ltr" error={wrong('nameFr')} {...register('nameFr')} />
          <Field label={t('common.nameAr')} dir="rtl" error={wrong('nameAr')} {...register('nameAr')} />
          <Field
            label={t('laundries.columns.phone')}
            type="tel"
            dir="ltr"
            error={wrong('phone')}
            {...register('phone')}
          />
          <Field
            label={t('laundries.payoutPhone')}
            type="tel"
            dir="ltr"
            error={wrong('payoutPhone')}
            {...register('payoutPhone')}
          />
          <Field label={t('orders.new.line')} error={wrong('addressLine')} {...register('addressLine')} />
          <div>
            <Field
              label={t('orders.new.position')}
              dir="ltr"
              placeholder="18.1280, -15.9520"
              error={formState.errors.position ? t('orders.new.wrong.position') : undefined}
              {...register('position')}
            />
            {pin ? (
              <a
                className="text-sm underline"
                target="_blank"
                rel="noreferrer"
                href={`https://www.google.com/maps/search/?api=1&query=${pin.lat},${pin.lng}`}
              >
                {t('common.seeOnMap')}
              </a>
            ) : null}
          </div>
          <Field
            label={t('laundries.capacity')}
            type="number"
            min={1}
            error={wrong('dailyCapacity')}
            {...register('dailyCapacity')}
          />
          <Field
            label={t('laundries.contract')}
            type="date"
            error={wrong('contractSignedOn')}
            {...register('contractSignedOn')}
          />
          <Select
            label={t('laundries.columns.status')}
            shown
            value={values.status ?? 'active'}
            onChange={(status) => setValue('status', status as Values['status'])}
          >
            {(['active', 'paused', 'ended'] as const).map((status) => (
              <option key={status} value={status}>
                {t(`laundries.states.${status}`)}
              </option>
            ))}
          </Select>
          <div className="sm:col-span-2">
            <RefusalText refusal={refusal} />
            <div className="mt-2 flex gap-2">
              <Button type="submit" disabled={formState.isSubmitting}>
                {t('common.save')}
              </Button>
              <Button tone="quiet" onClick={() => navigate('/laundries')}>
                {t('common.close')}
              </Button>
            </div>
          </div>
        </form>
      </Sheet>
    </section>
  );
}
