import { useMutation, useQueryClient } from '@tanstack/react-query';
import { useState } from 'react';
import { useTranslation } from 'react-i18next';
import { refundPayment } from '@/api/generated/admin-finance/admin-finance';
import { formatMoney, type Locale } from '@/lib/format';
import { useIdempotency } from '@/lib/idempotency';
import { useRefusal } from '@/lib/refusal';
import { Button, Field, RefusalText } from '@/ui/controls';
import { Dialog } from '@/ui/dialog';

/** The money goes back by hand, with Bankily. This writes it down. */
export function RefundDialog({
  paymentId,
  orderCode,
  paid,
  onClose,
}: {
  paymentId: string;
  orderCode: string;
  paid: number;
  onClose: () => void;
}) {
  const { t, i18n } = useTranslation();
  const queries = useQueryClient();
  const idempotency = useIdempotency();
  const { refusal, fail, clear } = useRefusal();
  const [amount, setAmount] = useState('');
  const [reference, setReference] = useState('');
  const [reason, setReason] = useState('');
  const right = /^[1-9]\d{0,7}$/.test(amount) && Number(amount) <= paid;
  const refund = useMutation({
    mutationFn: () => {
      const body = { amount: Number(amount), reference: reference.trim(), reason: reason.trim() };
      return refundPayment(paymentId, body, { headers: idempotency.headers(body) });
    },
    onMutate: clear,
    onSuccess: () => {
      onClose();
      return queries.invalidateQueries();
    },
    onError: fail,
  });
  return (
    <Dialog title={t('finance.refund.title', { code: orderCode })} onClose={onClose}>
      <p className="mt-2 text-muted text-sm">
        {t('finance.refund.hint', { amount: formatMoney(paid, i18n.language as Locale) })}
      </p>
      <form
        className="mt-4 space-y-4"
        onSubmit={(event) => {
          event.preventDefault();
          refund.mutate();
        }}
      >
        <Field
          label={t('finance.refund.amount')}
          inputMode="numeric"
          dir="ltr"
          value={amount}
          onChange={(event) => setAmount(event.target.value.trim())}
        />
        <Field
          label={t('finance.refund.reference')}
          dir="ltr"
          maxLength={60}
          value={reference}
          onChange={(event) => setReference(event.target.value)}
        />
        <Field
          label={t('finance.refund.reason')}
          maxLength={300}
          value={reason}
          onChange={(event) => setReason(event.target.value)}
        />
        <RefusalText refusal={refusal} />
        <Button
          type="submit"
          className="w-full"
          disabled={!right || !reference.trim() || !reason.trim() || refund.isPending}
        >
          {t('finance.refund.submit')}
        </Button>
        <Button tone="quiet" className="w-full" onClick={onClose}>
          {t('common.close')}
        </Button>
      </form>
    </Dialog>
  );
}
