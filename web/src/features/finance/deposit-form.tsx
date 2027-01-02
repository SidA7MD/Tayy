import { useMutation, useQueryClient } from '@tanstack/react-query';
import { useState } from 'react';
import { useTranslation } from 'react-i18next';
import { getGetFinanceQueryKey, recordDeposit } from '@/api/generated/admin-finance/admin-finance';
import { formatMoney, type Locale } from '@/lib/format';
import { useIdempotency } from '@/lib/idempotency';
import { useRefusal } from '@/lib/refusal';
import { Button, Field, RefusalText } from '@/ui/controls';
import { Sheet } from '@/ui/states';

/** The cash that drivers hand over goes to Bankily, from which the laundries are paid. Without this the two balances lie. */
export function DepositForm({ cashAtOffice }: { cashAtOffice: number }) {
  const { t, i18n } = useTranslation();
  const locale = i18n.language as Locale;
  const queries = useQueryClient();
  const idempotency = useIdempotency();
  const { refusal, fail, clear } = useRefusal();
  const [amount, setAmount] = useState('');
  const [reference, setReference] = useState('');
  const deposit = useMutation({
    mutationFn: () => {
      const body = { amount: Number(amount) || 0, reference: reference.trim() };
      return recordDeposit(body, { headers: idempotency.headers(body) });
    },
    onMutate: clear,
    onSuccess: () => {
      idempotency.done();
      setAmount('');
      setReference('');
      void queries.invalidateQueries({ queryKey: getGetFinanceQueryKey() });
    },
    onError: fail,
  });
  const tooMuch = Number(amount) > cashAtOffice || refusal?.fields.amount;
  return (
    <Sheet>
      <h2 className="font-semibold">{t('finance.deposit.title')}</h2>
      <p className="mt-1 text-muted text-sm">{t('finance.deposit.hint')}</p>
      <form
        className="mt-3 flex flex-wrap items-end gap-3"
        onSubmit={(event) => {
          event.preventDefault();
          deposit.mutate();
        }}
      >
        <Field
          label={t('finance.deposit.amount')}
          type="number"
          min={1}
          value={amount}
          error={
            tooMuch
              ? t('finance.deposit.atMost', { amount: formatMoney(Math.max(cashAtOffice, 0), locale) })
              : undefined
          }
          onChange={(event) => setAmount(event.target.value)}
        />
        <Field
          label={t('finance.deposit.reference')}
          dir="ltr"
          maxLength={60}
          value={reference}
          onChange={(event) => setReference(event.target.value)}
        />
        <Button
          type="submit"
          disabled={deposit.isPending || !(Number(amount) > 0) || !reference.trim() || !!tooMuch}
        >
          {t('finance.deposit.submit')}
        </Button>
      </form>
      {deposit.isSuccess ? (
        <p role="status" className="mt-2 font-medium text-green-800 text-sm">
          {t('finance.deposit.done')}
        </p>
      ) : null}
      {refusal?.fields.amount ? null : <RefusalText refusal={refusal} />}
    </Sheet>
  );
}
