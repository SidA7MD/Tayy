import { useMutation } from '@tanstack/react-query';
import { useState } from 'react';
import { useTranslation } from 'react-i18next';
import { adjustPrice } from '@/api/generated/admin-orders/admin-orders';
import type { AdminOrder } from '@/api/generated/thiyabiAPI.schemas';
import { formatMoney, type Locale } from '@/lib/format';
import { useIdempotency } from '@/lib/idempotency';
import { useRefusal } from '@/lib/refusal';
import { Button, Field, RefusalText, Select } from '@/ui/controls';
import { Dialog } from '@/ui/dialog';

/** After the count and before the payment: a discount for a stain, or a piece that was forgotten. */
export function AdjustDialog({
  order,
  onChanged,
  onClose,
}: {
  order: AdminOrder;
  onChanged: (order: AdminOrder) => void;
  onClose: () => void;
}) {
  const { t, i18n } = useTranslation();
  const idempotency = useIdempotency();
  const { refusal, fail, clear } = useRefusal();
  const [way, setWay] = useState('less');
  const [typed, setTyped] = useState('');
  const [reason, setReason] = useState('');
  const total = order.price?.total ?? 0;
  const amount = /^[1-9]\d{0,5}$/.test(typed) ? Number(typed) * (way === 'less' ? -1 : 1) : 0;
  const adjust = useMutation({
    mutationFn: () => {
      const body = { amount, reason: reason.trim() };
      return adjustPrice(order.id, body, { headers: idempotency.headers(body) });
    },
    onMutate: clear,
    onSuccess: (next) => {
      idempotency.done();
      onChanged(next);
    },
    onError: fail,
  });
  return (
    <Dialog title={t('orders.adjust.title', { code: order.code })} onClose={onClose}>
      <form
        className="mt-4 space-y-4"
        onSubmit={(event) => {
          event.preventDefault();
          adjust.mutate();
        }}
      >
        <Select label={t('orders.adjust.way')} shown value={way} onChange={setWay}>
          <option value="less">{t('orders.adjust.less')}</option>
          <option value="more">{t('orders.adjust.more')}</option>
        </Select>
        <Field
          label={t('orders.adjust.amount')}
          inputMode="numeric"
          dir="ltr"
          value={typed}
          onChange={(event) => setTyped(event.target.value.trim())}
        />
        <Field
          label={t('orders.adjust.reason')}
          maxLength={300}
          value={reason}
          onChange={(event) => setReason(event.target.value)}
        />
        <p className="flex justify-between rounded-control bg-page px-4 py-3 text-sm">
          {t('orders.adjust.newTotal')}
          <strong>{formatMoney(Math.max(0, total + amount), i18n.language as Locale)}</strong>
        </p>
        <RefusalText refusal={refusal} />
        <Button
          type="submit"
          className="w-full"
          disabled={amount === 0 || total + amount < 0 || !reason.trim() || adjust.isPending}
        >
          {t('orders.adjust.submit')}
        </Button>
        <Button tone="quiet" className="w-full" onClick={onClose}>
          {t('common.close')}
        </Button>
      </form>
    </Dialog>
  );
}
