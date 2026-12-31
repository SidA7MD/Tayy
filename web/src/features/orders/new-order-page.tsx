import { zodResolver } from '@hookform/resolvers/zod';
import { useQueryClient } from '@tanstack/react-query';
import { useEffect, useRef } from 'react';
import { useForm, useWatch } from 'react-hook-form';
import { useTranslation } from 'react-i18next';
import { useNavigate } from 'react-router';
import { z } from 'zod';
import {
  createAdminOrder,
  getGetAdminOrderQueryKey,
  getListAdminOrdersQueryKey,
  getListAdminSlotsQueryKey,
  useGetAdminOrder,
  useListAdminOrders,
} from '@/api/generated/admin-orders/admin-orders';
import { useListCategories, useListZones } from '@/api/generated/public/public';
import type { AdminOrderInput } from '@/api/generated/tayyAPI.schemas';
import { ApiError } from '@/api/http';
import { useIdempotency } from '@/lib/idempotency';
import { positionOf } from '@/lib/position';
import { useRefusal } from '@/lib/refusal';
import { can, useSession } from '@/lib/session';
import { Button, Checkbox, Field, RefusalText, Select } from '@/ui/controls';
import { PageHeader } from '@/ui/page-header';
import { WindowSelect } from './window-select';

const phone = /^[234][0-9]{7}$/;
const digits = (text: string) => text.replace(/[\s.-]/g, '').replace(/^(\+|00)?222(?=\d{8}$)/, '');

const form = z.object({
  phone: z.string().refine((text) => phone.test(digits(text))),
  name: z.string().trim().min(1).max(120),
  kind: z.enum(['home', 'work', 'other']),
  zoneId: z.string().min(1),
  line: z.string().trim().min(1).max(200),
  driverNote: z.string().max(200),
  position: z.string().refine((text) => positionOf(text) !== undefined),
  slotId: z.string().min(1),
  bags: z.coerce.number<string>().int().min(1).max(20),
  pieces: z.record(z.string(), z.string()),
  separateWhites: z.boolean(),
  lightStarch: z.boolean(),
  paymentMethod: z.enum(['cash', 'bankily']),
});
type Values = z.input<typeof form>;

const empty: Values = {
  phone: '',
  name: '',
  kind: 'home',
  zoneId: '',
  line: '',
  driverNote: '',
  position: '',
  slotId: '',
  bags: '1',
  pieces: {},
  separateWhites: false,
  lightStarch: false,
  paymentMethod: 'cash',
};

/** The API's field names, and the fields of this form that hold them. */
const places: Record<string, keyof Values> = {
  customerPhone: 'phone',
  customerName: 'name',
  'address.kind': 'kind',
  'address.label': 'kind',
  'address.zoneId': 'zoneId',
  'address.line': 'line',
  'address.driverNote': 'driverNote',
  'address.location': 'position',
  slotId: 'slotId',
  bags: 'bags',
  estimate: 'pieces',
  paymentMethod: 'paymentMethod',
};

/**
 * "Nouvelle commande", for someone who calls or writes on WhatsApp. The phone comes first: a known customer fills the
 * rest from the last order. Then the order opens, with the pickup code to read aloud.
 */
export default function NewOrderPage() {
  const { t, i18n } = useTranslation();
  const { data: session } = useSession();
  const navigate = useNavigate();
  const queries = useQueryClient();
  const idempotency = useIdempotency();
  const { refusal, fail, clear } = useRefusal();
  const zones = useListZones();
  const categories = useListCategories();
  const { register, handleSubmit, control, setValue, setError, getValues, reset, formState } = useForm({
    resolver: zodResolver(form),
    defaultValues: empty,
    mode: 'onTouched',
  });
  const values = useWatch({ control });

  // The last order of this phone, read once the number is complete.
  const typed = digits(values.phone ?? '');
  const complete = phone.test(typed);
  const search = useListAdminOrders({ q: `+222${typed}`, limit: 1 }, { query: { enabled: complete } });
  const lastId = complete ? search.data?.items[0]?.id : undefined;
  const last = useGetAdminOrder(lastId ?? '', { query: { enabled: !!lastId } });
  const filled = useRef<string>(undefined);
  useEffect(() => {
    const order = last.data;
    if (!order || order.id !== lastId || filled.current === typed) return;
    filled.current = typed;
    const { address } = order;
    reset(
      {
        ...getValues(),
        name: order.customer.name,
        kind: address.kind,
        zoneId: address.zone.id,
        line: address.line,
        driverNote: address.driverNote ?? '',
        position: `${address.location.lat.toFixed(6)}, ${address.location.lng.toFixed(6)}`,
      },
      { keepDirty: true, keepTouched: true },
    );
  }, [last.data, lastId, typed, reset, getValues]);

  if (!can(session, 'orders.create')) {
    return <p className="rounded-card border border-line bg-card p-6">{t('shell.forbidden')}</p>;
  }

  const submit = handleSubmit(async (order) => {
    clear();
    const location = positionOf(order.position);
    if (!location) return;
    const estimate = Object.entries(order.pieces)
      .map(([categoryId, quantity]) => ({ categoryId, quantity: Number(quantity) || 0 }))
      .filter((item) => item.quantity > 0);
    const body: AdminOrderInput = {
      customerName: order.name,
      customerPhone: `+222${digits(order.phone)}`,
      address: {
        kind: order.kind,
        label: t(`orders.new.${order.kind}`),
        zoneId: order.zoneId,
        line: order.line,
        driverNote: order.driverNote.trim() || null,
        location,
      },
      slotId: order.slotId,
      bags: order.bags,
      estimate: estimate.length > 0 ? estimate : undefined,
      separateWhites: order.separateWhites,
      lightStarch: order.lightStarch,
      paymentMethod: order.paymentMethod,
    };
    try {
      const created = await createAdminOrder(body, { headers: idempotency.headers(body) });
      idempotency.done();
      queries.setQueryData(getGetAdminOrderQueryKey(created.id), created);
      void queries.invalidateQueries({ queryKey: getListAdminOrdersQueryKey() });
      void queries.invalidateQueries({ queryKey: getListAdminSlotsQueryKey() });
      navigate(`/orders?order=${created.code}`, { replace: true });
    } catch (error) {
      fail(error);
      if (!(error instanceof ApiError)) return;
      if (error.code === 'slot_full') {
        setValue('slotId', '');
        setError('slotId', {}, { shouldFocus: true });
        void queries.invalidateQueries({ queryKey: getListAdminSlotsQueryKey() });
      }
      if (error.code === 'zone_closed') setError('zoneId', {}, { shouldFocus: true });
      Object.keys(error.fields ?? {}).forEach((field, i) => {
        const place = places[field];
        if (place) setError(place, { type: error.fields?.[field]?.[0] }, { shouldFocus: i === 0 });
      });
    }
  });

  const wrong = (field: keyof Values) => {
    const error = formState.errors[field];
    if (!error) return undefined;
    if (error.type === 'outside_zone') return t('orders.new.outsideZone');
    if (error.type === 'blocked') return t('orders.new.blocked');
    return t(`orders.new.wrong.${field}`);
  };
  const arabic = i18n.language === 'ar';

  return (
    <section className="max-w-3xl">
      <PageHeader title={t('orders.new.title')} subtitle={t('orders.new.subtitle')} />
      <form className="mt-4 space-y-4" onSubmit={submit} noValidate>
        <Block title={t('orders.new.customer')}>
          <Field
            label={t('orders.new.phone')}
            type="tel"
            dir="ltr"
            autoFocus
            placeholder="45 00 00 00"
            error={wrong('phone')}
            {...register('phone')}
          />
          <Field label={t('orders.new.name')} error={wrong('name')} {...register('name')} />
          {complete && search.isSuccess ? (
            <p role="status" className="text-muted text-sm sm:col-span-2">
              {lastId ? t('orders.new.known') : t('orders.new.unknown')}
            </p>
          ) : null}
        </Block>
        <Block title={t('orders.new.address')}>
          <Select
            label={t('orders.new.kind')}
            shown
            value={values.kind ?? 'home'}
            onChange={(kind) => setValue('kind', kind as Values['kind'])}
          >
            {(['home', 'work', 'other'] as const).map((kind) => (
              <option key={kind} value={kind}>
                {t(`orders.new.${kind}`)}
              </option>
            ))}
          </Select>
          <Select
            label={t('orders.new.zone')}
            shown
            value={values.zoneId ?? ''}
            error={wrong('zoneId')}
            onChange={(zoneId) => setValue('zoneId', zoneId, { shouldValidate: true })}
          >
            <option value="">{t('orders.new.choose')}</option>
            {zones.data?.map((zone) => (
              <option key={zone.id} value={zone.id} disabled={!zone.isOpen}>
                {arabic ? zone.name.ar : zone.name.fr}
                {zone.isOpen ? '' : ` · ${t('orders.new.closed')}`}
              </option>
            ))}
          </Select>
          <Field label={t('orders.new.line')} error={wrong('line')} {...register('line')} />
          <Field label={t('orders.edit.driverNote')} maxLength={200} {...register('driverNote')} />
          <div className="sm:col-span-2">
            <Field
              label={t('orders.new.position')}
              dir="ltr"
              placeholder="https://maps.google.com/?q=18.1265,-15.9558"
              error={wrong('position')}
              {...register('position')}
            />
            <p className="mt-1 text-muted text-xs">{t('orders.new.positionHint')}</p>
          </div>
        </Block>
        <Block title={t('orders.new.order')}>
          <WindowSelect
            value={values.slotId ?? ''}
            error={wrong('slotId')}
            onChange={(slotId) => setValue('slotId', slotId, { shouldValidate: true })}
          />
          <Field
            label={t('orders.columns.bags')}
            type="number"
            min={1}
            max={20}
            error={wrong('bags')}
            {...register('bags')}
          />
          <Checkbox label={t('orders.new.separateWhites')} {...register('separateWhites')} />
          <Checkbox label={t('orders.new.lightStarch')} {...register('lightStarch')} />
          <fieldset className="sm:col-span-2">
            <legend className="font-medium text-sm">{t('orders.new.pieces')}</legend>
            <div className="mt-1 grid grid-cols-3 gap-2">
              {categories.data?.map((category) => (
                <Field
                  key={category.id}
                  label={arabic ? category.name.ar : category.name.fr}
                  type="number"
                  min={0}
                  max={500}
                  {...register(`pieces.${category.id}`)}
                />
              ))}
            </div>
            {wrong('pieces') ? <p className="mt-1 text-red-700 text-sm">{wrong('pieces')}</p> : null}
          </fieldset>
          <Select
            label={t('orders.correct.method')}
            shown
            value={values.paymentMethod ?? 'cash'}
            onChange={(method) => setValue('paymentMethod', method as Values['paymentMethod'])}
          >
            <option value="cash">{t('orders.correct.cash')}</option>
            <option value="bankily">{t('orders.correct.bankily')}</option>
          </Select>
        </Block>
        <RefusalText refusal={refusal} />
        <div className="flex gap-2">
          <Button type="submit" disabled={formState.isSubmitting}>
            {t('orders.new.submit')}
          </Button>
          <Button tone="quiet" onClick={() => navigate('/orders')}>
            {t('common.close')}
          </Button>
        </div>
      </form>
    </section>
  );
}

function Block({ title, children }: { title: string; children: React.ReactNode }) {
  return (
    <fieldset className="rounded-card border border-line bg-card p-4">
      <legend className="float-start mb-3 w-full font-semibold">{title}</legend>
      <div className="clear-both grid gap-4 sm:grid-cols-2">{children}</div>
    </fieldset>
  );
}
