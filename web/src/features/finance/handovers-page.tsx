import { useMutation, useQueryClient } from '@tanstack/react-query';
import { useState } from 'react';
import { useTranslation } from 'react-i18next';
import { confirmHandover, useListHandovers } from '@/api/generated/admin-finance/admin-finance';
import type { Handover } from '@/api/generated/thiyabiAPI.schemas';
import { formatDay, formatMoney, formatTime, type Locale } from '@/lib/format';
import { useIdempotency } from '@/lib/idempotency';
import { useRefusal } from '@/lib/refusal';
import { Button, Field, RefusalText } from '@/ui/controls';
import { Loaded, Sheet, Table } from '@/ui/states';
import { FinanceHeader } from './tabs';

/** The cash each driver brought back: type what you counted, then confirm. */
export default function HandoversPage() {
  const { t, i18n } = useTranslation();
  const locale = i18n.language as Locale;
  const handovers = useListHandovers();
  return (
    <section>
      <FinanceHeader subtitle={t('finance.handovers.subtitle')} />
      <Loaded query={handovers}>
        {(rows) => {
          const waiting = rows.filter((row) => row.status === 'declared');
          const counted = rows.filter((row) => row.status === 'confirmed');
          return (
            <>
              {waiting.length === 0 ? (
                <Sheet>
                  <p className="py-6 text-center text-muted">{t('finance.handovers.empty')}</p>
                </Sheet>
              ) : (
                waiting.map((row) => <ToCount key={row.id} handover={row} />)
              )}
              {counted.length > 0 ? (
                <Sheet>
                  <h2 className="mb-2 font-semibold">{t('finance.handovers.counted')}</h2>
                  <Table
                    columns={['driver', 'day', 'expected', 'counted', 'gap'].map((c) =>
                      t(`finance.handovers.columns.${c}`),
                    )}
                  >
                    {counted.map((row) => (
                      <tr key={row.id} className="border-line border-b">
                        <td className="py-3 pe-3 font-semibold">
                          <bdi>{row.driverName}</bdi>
                        </td>
                        <td className="py-3 pe-3">{formatDay(row.declaredAt, locale)}</td>
                        <td className="py-3 pe-3">{formatMoney(row.expected, locale)}</td>
                        <td className="py-3 pe-3">{formatMoney(row.counted ?? 0, locale)}</td>
                        <td className="py-3">
                          <Gap value={row.difference ?? 0} locale={locale} />
                        </td>
                      </tr>
                    ))}
                  </Table>
                </Sheet>
              ) : null}
            </>
          );
        }}
      </Loaded>
    </section>
  );
}

function Gap({ value, locale }: { value: number; locale: Locale }) {
  const { t } = useTranslation();
  if (value === 0) return <span className="text-muted">{t('finance.handovers.exact')}</span>;
  return (
    <span className={value < 0 ? 'font-semibold text-red-700' : 'font-semibold'}>
      {t(value < 0 ? 'finance.handovers.missing' : 'finance.handovers.extra', {
        amount: formatMoney(Math.abs(value), locale),
      })}
    </span>
  );
}

function ToCount({ handover }: { handover: Handover }) {
  const { t, i18n } = useTranslation();
  const locale = i18n.language as Locale;
  const queries = useQueryClient();
  const idempotency = useIdempotency();
  const { refusal, fail, clear } = useRefusal();
  const [typed, setTyped] = useState('');
  const counted = /^\d{1,8}$/.test(typed) ? Number(typed) : undefined;
  const confirm = useMutation({
    mutationFn: (amount: number) => {
      const body = { counted: amount };
      return confirmHandover(handover.id, body, { headers: idempotency.headers(body) });
    },
    onMutate: clear,
    onSuccess: () => {
      idempotency.done();
      return queries.invalidateQueries();
    },
    onError: fail,
  });
  return (
    <Sheet>
      <div className="flex flex-wrap items-end gap-x-8 gap-y-3">
        <div>
          <h2 className="font-semibold">
            <bdi>{handover.driverName}</bdi>
          </h2>
          <p className="text-muted text-sm">
            {formatDay(handover.declaredAt, locale)} · {formatTime(handover.declaredAt, locale)}
          </p>
        </div>
        <dl className="flex gap-8 text-sm">
          <div>
            <dt className="text-muted">{t('finance.handovers.columns.expected')}</dt>
            <dd className="font-bold text-lg">{formatMoney(handover.expected, locale)}</dd>
          </div>
          <div>
            <dt className="text-muted">{t('finance.handovers.declared')}</dt>
            <dd className="font-bold text-lg">{formatMoney(handover.declared, locale)}</dd>
          </div>
        </dl>
        <form
          className="ms-auto flex flex-wrap items-end gap-3"
          onSubmit={(event) => {
            event.preventDefault();
            if (counted !== undefined) confirm.mutate(counted);
          }}
        >
          <Field
            label={t('finance.handovers.youCounted')}
            inputMode="numeric"
            dir="ltr"
            className="w-40"
            value={typed}
            onChange={(event) => setTyped(event.target.value.trim())}
          />
          <Button type="submit" disabled={counted === undefined || confirm.isPending}>
            {t('finance.handovers.confirm')}
          </Button>
        </form>
      </div>
      {counted !== undefined && counted !== handover.expected ? (
        <p className="mt-3 text-sm">
          <Gap value={counted - handover.expected} locale={locale} />{' '}
          <span className="text-muted">{t('finance.handovers.gapHint')}</span>
        </p>
      ) : null}
      <RefusalText refusal={refusal} />
    </Sheet>
  );
}
