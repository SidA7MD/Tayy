import { useMutation, useQueryClient } from '@tanstack/react-query';
import { useState } from 'react';
import { useTranslation } from 'react-i18next';
import {
  createPriceVersion,
  getListAdminCategoriesQueryKey,
  getListPriceVersionsQueryKey,
} from '@/api/generated/admin-services-and-prices/admin-services-and-prices';
import type { AdminCategory, PriceRow } from '@/api/generated/thiyabiAPI.schemas';
import { ApiError } from '@/api/http';
import { useFieldText } from '@/lib/form';
import { formatDay, formatMoney, type Locale } from '@/lib/format';
import { useRefusal } from '@/lib/refusal';
import { Button, Field, RefusalText } from '@/ui/controls';
import { Dialog } from '@/ui/dialog';
import { Table } from '@/ui/states';
import { exampleOrder } from './example';

const whole = (text: string) => (/^\d{1,6}$/.test(text.trim()) ? Number(text) : undefined);

/**
 * A new price list, in two steps: type it, then see old and new side by side before publishing. A list that has
 * started is never edited, so a mistake is corrected with another one.
 */
export function PublishDialog({ categories, onClose }: { categories: AdminCategory[]; onClose: () => void }) {
  const { t, i18n } = useTranslation();
  const locale = i18n.language as Locale;
  const queries = useQueryClient();
  const textOf = useFieldText();
  const { refusal, fail, clear } = useRefusal();
  const [typed, setTyped] = useState(() =>
    Object.fromEntries(
      categories.map((c) => [c.id, { customer: String(c.customerPrice), laundry: String(c.laundryPrice) }]),
    ),
  );
  const [day, setDay] = useState('');
  const [note, setNote] = useState('');
  const [checking, setChecking] = useState(false);
  const [tried, setTried] = useState(false);

  const nameOf = (category: AdminCategory) => (locale === 'ar' ? category.name.ar : category.name.fr);
  const draft = categories.map((category) => ({
    category,
    customer: whole(typed[category.id]?.customer ?? ''),
    laundry: whole(typed[category.id]?.laundry ?? ''),
  }));
  const prices = draft.flatMap(({ category, customer, laundry }) =>
    customer === undefined || laundry === undefined
      ? []
      : [{ categoryId: category.id, customerPrice: customer, laundryPrice: laundry }],
  );
  const complete = prices.length === categories.length && prices.every((price) => price.customerPrice > 0);
  const loss = prices.some((price) => price.customerPrice < price.laundryPrice);

  const publish = useMutation({
    mutationFn: () =>
      createPriceVersion({
        // Nouakchott is UTC+0: a day starts at midnight UTC.
        effectiveFrom: day ? `${day}T00:00:00Z` : new Date().toISOString(),
        note: note.trim() || null,
        prices,
      }),
    onMutate: clear,
    onSuccess: async () => {
      await Promise.all([
        queries.invalidateQueries({ queryKey: getListAdminCategoriesQueryKey() }),
        queries.invalidateQueries({ queryKey: getListPriceVersionsQueryKey() }),
      ]);
      onClose();
    },
    onError: (error) => {
      fail(error);
      if (error instanceof ApiError) setChecking(false);
    },
  });

  if (checking) {
    const old: PriceRow[] = categories.map((c) => ({
      categoryId: c.id,
      customerPrice: c.customerPrice,
      laundryPrice: c.laundryPrice,
    }));
    const before = exampleOrder(old, categories);
    const after = exampleOrder(prices, categories);
    const change = (from: number, to: number) =>
      from === to ? (
        formatMoney(to, locale)
      ) : (
        <>
          <s className="text-muted">{formatMoney(from, locale)}</s> <b>{formatMoney(to, locale)}</b>
        </>
      );
    return (
      <Dialog title={t('prices.check')} onClose={onClose}>
        <p className="mt-1 text-muted text-sm">
          {day ? t('prices.startsOn', { day: formatDay(`${day}T00:00:00Z`, locale) }) : t('prices.startsNow')}
        </p>
        <Table columns={['garment', 'customer', 'laundry'].map((c) => t(`prices.columns.${c}`))}>
          {draft.map(({ category, customer = 0, laundry = 0 }) => (
            <tr key={category.id} className="border-line border-b">
              <td className="py-2 pe-3">{nameOf(category)}</td>
              <td className="py-2 pe-3">{change(category.customerPrice, customer)}</td>
              <td className="py-2">{change(category.laundryPrice, laundry)}</td>
            </tr>
          ))}
        </Table>
        {before && after ? (
          <p className="mt-3 rounded-control bg-amber-soft p-3 text-sm">
            {t('prices.example')} {change(before.customer, after.customer)} ·{' '}
            {t('prices.exampleMargin', { amount: formatMoney(after.margin, locale) })}
          </p>
        ) : null}
        {loss ? <p className="mt-3 font-medium text-red-800 text-sm">{t('prices.loss')}</p> : null}
        <p className="mt-3 text-muted text-sm">{t('prices.oldOrders')}</p>
        <Button className="mt-4 w-full" disabled={publish.isPending} onClick={() => publish.mutate()}>
          {t('prices.publish')}
        </Button>
        <Button
          tone="quiet"
          className="mt-2 w-full"
          disabled={publish.isPending}
          onClick={() => setChecking(false)}
        >
          {t('prices.back')}
        </Button>
      </Dialog>
    );
  }

  const errorOf = (text: string, positive = false) => {
    const amount = whole(text);
    return tried && (amount === undefined || (positive && amount === 0))
      ? t('fields.wholeAmount')
      : undefined;
  };
  return (
    <Dialog title={t('prices.change')} onClose={onClose}>
      <form
        className="mt-4 space-y-4"
        noValidate
        onSubmit={(event) => {
          event.preventDefault();
          setTried(true);
          if (complete) setChecking(true);
        }}
      >
        {categories.map((category) => {
          const row = typed[category.id] ?? { customer: '', laundry: '' };
          const set = (more: Partial<typeof row>) =>
            setTyped({ ...typed, [category.id]: { ...row, ...more } });
          return (
            <fieldset key={category.id}>
              <legend className="font-semibold text-sm">{nameOf(category)}</legend>
              <div className="mt-1 grid grid-cols-2 gap-2">
                <Field
                  label={t('prices.columns.customer')}
                  inputMode="numeric"
                  value={row.customer}
                  error={errorOf(row.customer, true)}
                  onChange={(event) => set({ customer: event.target.value })}
                />
                <Field
                  label={t('prices.columns.laundry')}
                  inputMode="numeric"
                  value={row.laundry}
                  error={errorOf(row.laundry)}
                  onChange={(event) => set({ laundry: event.target.value })}
                />
              </div>
            </fieldset>
          );
        })}
        <div>
          <Field
            label={t('prices.from')}
            type="date"
            value={day}
            min={new Date(Date.now() + 86_400_000).toISOString().slice(0, 10)}
            error={
              refusal?.fields.effectiveFrom ? textOf({ type: refusal.fields.effectiveFrom[0] }) : undefined
            }
            onChange={(event) => setDay(event.target.value)}
          />
          <p className="mt-1 text-muted text-xs">{t('prices.fromHint')}</p>
        </div>
        <Field
          label={t('prices.note')}
          value={note}
          maxLength={200}
          onChange={(event) => setNote(event.target.value)}
        />
        <RefusalText refusal={refusal} />
        <Button type="submit" className="w-full">
          {t('prices.compare')}
        </Button>
        <Button tone="quiet" className="w-full" onClick={onClose}>
          {t('common.close')}
        </Button>
      </form>
    </Dialog>
  );
}
