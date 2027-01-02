import { keepPreviousData } from '@tanstack/react-query';
import { useState } from 'react';
import { useTranslation } from 'react-i18next';
import { getExportFinanceUrl, useGetFinance } from '@/api/generated/admin-finance/admin-finance';
import { formatMoney, formatNumber, type Locale, today } from '@/lib/format';
import { Field } from '@/ui/controls';
import { Loaded, Sheet } from '@/ui/states';
import { DepositForm } from './deposit-form';
import { FinanceHeader } from './tabs';

/** What came in, what it cost and what is left in a period; then where the money is now. */
export default function FinancePage() {
  const { t, i18n } = useTranslation();
  const locale = i18n.language as Locale;
  const [from, setFrom] = useState(() => `${today().slice(0, 7)}-01`);
  const [to, setTo] = useState(today);
  const right = from !== '' && to !== '' && from <= to;
  const summary = useGetFinance(
    { from, to },
    { query: { enabled: right, placeholderData: keepPreviousData } },
  );
  return (
    <section>
      <FinanceHeader subtitle={t('finance.summary.subtitle')} />
      <Sheet className="flex flex-wrap items-end gap-3">
        <Field
          label={t('finance.summary.from')}
          type="date"
          max={to}
          value={from}
          onChange={(event) => setFrom(event.target.value)}
        />
        <Field
          label={t('finance.summary.to')}
          type="date"
          min={from}
          value={to}
          onChange={(event) => setTo(event.target.value)}
        />
        {right ? (
          <a
            className="ms-auto rounded-control border border-navy px-4 py-2.5 font-semibold"
            href={`/v1${getExportFinanceUrl({ from, to })}`}
            download
          >
            {t('finance.summary.export')}
          </a>
        ) : null}
      </Sheet>
      <Loaded query={summary}>
        {(s) => (
          <>
            <Sheet>
              <h2 className="font-semibold">
                {t('finance.summary.orders', { count: s.orders, shown: formatNumber(s.orders) })}
              </h2>
              <dl className="mt-3 text-sm">
                <Amount label={t('finance.summary.revenue')} value={s.revenue} locale={locale} />
                <Amount label={t('finance.summary.laundryCost')} value={-s.laundryCost} locale={locale} />
                <Amount label={t('finance.summary.refunds')} value={-s.refunds} locale={locale} />
                <Amount label={t('finance.summary.cashShortage')} value={-s.cashShortage} locale={locale} />
                <div className="mt-3 flex items-center justify-between rounded-control bg-navy px-4 py-3 text-card">
                  <dt>{t('finance.summary.margin')}</dt>
                  <dd className="font-bold text-amber text-xl">{formatMoney(s.margin, locale)}</dd>
                </div>
              </dl>
            </Sheet>
            <h2 className="mt-6 font-semibold">{t('finance.summary.now')}</h2>
            <dl className="mt-3 grid grid-cols-2 gap-3 xl:grid-cols-4">
              {(['cashWithDrivers', 'cashAtOffice', 'bankilyBalance', 'owedToLaundries'] as const).map(
                (key) => (
                  <div key={key} className="rounded-card border border-line bg-card p-4">
                    <dt className="text-muted text-sm">{t(`finance.summary.${key}`)}</dt>
                    <dd className="mt-1 font-bold text-xl">{formatMoney(s[key], locale)}</dd>
                  </div>
                ),
              )}
            </dl>
            {s.cashAtOffice > 0 ? <DepositForm cashAtOffice={s.cashAtOffice} /> : null}
          </>
        )}
      </Loaded>
    </section>
  );
}

function Amount({ label, value, locale }: { label: string; value: number; locale: Locale }) {
  return (
    <div className="flex justify-between gap-4 border-line border-b py-2.5">
      <dt className="text-muted">{label}</dt>
      <dd className="font-medium">{formatMoney(value === 0 ? 0 : value, locale)}</dd>
    </div>
  );
}
