import { useMutation } from '@tanstack/react-query';
import { useState } from 'react';
import { useTranslation } from 'react-i18next';
import { forceTransition } from '@/api/generated/admin-orders/admin-orders';
import { useListCategories } from '@/api/generated/public/public';
import type { AdminOrder, TransitionInput } from '@/api/generated/thiyabiAPI.schemas';
import { useIdempotency } from '@/lib/idempotency';
import { useRefusal } from '@/lib/refusal';
import { Button, Field, RefusalText, Select } from '@/ui/controls';
import { Dialog } from '@/ui/dialog';
import { mainPath } from './status';

type State = TransitionInput['to'];
const reached = (state: State, mark: (typeof mainPath)[number]) =>
  (mainPath as readonly string[]).indexOf(state) >= mainPath.indexOf(mark);

/** "Corriger l'état": a phone died, someone forgot a tap. The count and the payment are typed here when they are missing. */
export function CorrectDialog({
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
  // Without a laundry, an order can only be cancelled by hand: sending it is the way on.
  const states = [...mainPath, 'cancelled' as const].filter(
    (state) => state !== order.status && (order.laundry || state === 'cancelled'),
  );
  // The forgotten tap is nearly always the next step, so it is the one proposed.
  const following = mainPath[(mainPath as readonly string[]).indexOf(order.status) + 1];
  const [to, setTo] = useState<State>(
    following && states.includes(following) ? following : (states[0] ?? 'cancelled'),
  );
  const [reason, setReason] = useState('');
  const [pieces, setPieces] = useState<Record<string, string>>({});
  const [method, setMethod] = useState<'cash' | 'bankily' | 'already_paid'>(
    order.paymentStatus === 'paid' ? 'already_paid' : 'cash',
  );
  const [reference, setReference] = useState('');
  const [amount, setAmount] = useState(order.price?.kind === 'final' ? String(order.price.total) : '');

  // One time for the whole dialog: the same form sent again after a lost answer keeps its key.
  const [occurredAt] = useState(() => new Date().toISOString());

  const needsCount = to !== 'cancelled' && reached(to, 'washing') && order.price?.kind !== 'final';
  const needsPayment = to === 'delivered';
  const categories = useListCategories({ query: { enabled: needsCount, staleTime: 300_000 } });

  const correct = useMutation({
    mutationFn: () => {
      const body: TransitionInput = {
        to,
        reason: reason.trim(),
        items: needsCount
          ? Object.entries(pieces)
              .map(([categoryId, quantity]) => ({ categoryId, quantity: Number(quantity) || 0 }))
              .filter((item) => item.quantity > 0)
          : undefined,
        payment: needsPayment
          ? {
              method,
              amount: method === 'already_paid' ? 0 : Number(amount) || 0,
              reference: reference.trim() || null,
              occurredAt,
            }
          : undefined,
      };
      return forceTransition(order.id, body, { headers: idempotency.headers(body) });
    },
    onMutate: clear,
    onSuccess: onChanged,
    onError: fail,
  });

  /** The API's field codes, in words. "must_equal:638" is the amount it expects. */
  const errorOf = (field: string) => {
    const code = refusal?.fields[field]?.[0];
    if (!code) return undefined;
    const [name, value] = code.split(':');
    return t(`fields.${name}`, { value, defaultValue: t('errors.validation_failed') });
  };

  return (
    <Dialog title={t('orders.correct.title', { code: order.code })} onClose={onClose}>
      <p className="mt-1 text-muted text-sm">{t('orders.correct.hint')}</p>
      <form
        className="mt-4 space-y-4"
        onSubmit={(event) => {
          event.preventDefault();
          correct.mutate();
        }}
      >
        <Select label={t('orders.correct.to')} shown value={to} onChange={(value) => setTo(value as State)}>
          {states.map((state) => (
            <option key={state} value={state}>
              {t(`orders.exact.${state}`)}
            </option>
          ))}
        </Select>
        {needsCount ? (
          <fieldset>
            <legend className="font-medium text-sm">{t('orders.correct.count')}</legend>
            <div className="mt-1 grid grid-cols-3 gap-2">
              {categories.data?.map((category) => (
                <Field
                  key={category.id}
                  label={i18n.language === 'ar' ? category.name.ar : category.name.fr}
                  type="number"
                  min={0}
                  max={500}
                  value={pieces[category.id] ?? ''}
                  onChange={(event) => setPieces({ ...pieces, [category.id]: event.target.value })}
                />
              ))}
            </div>
            {errorOf('items') ? <p className="mt-1 text-red-700 text-sm">{errorOf('items')}</p> : null}
          </fieldset>
        ) : null}
        {needsPayment ? (
          <>
            <Select
              label={t('orders.correct.method')}
              shown
              value={method}
              error={errorOf('payment.method')}
              onChange={(value) => setMethod(value as typeof method)}
            >
              {(['cash', 'bankily', 'already_paid'] as const).map((one) => (
                <option key={one} value={one}>
                  {t(`orders.correct.${one}`)}
                </option>
              ))}
            </Select>
            {method === 'already_paid' ? null : (
              <Field
                label={t('orders.correct.amount')}
                type="number"
                min={0}
                value={amount}
                error={errorOf('payment.amount')}
                onChange={(event) => setAmount(event.target.value)}
              />
            )}
            {method === 'bankily' ? (
              <Field
                label={t('orders.correct.reference')}
                dir="ltr"
                maxLength={60}
                value={reference}
                error={errorOf('payment.reference')}
                onChange={(event) => setReference(event.target.value)}
              />
            ) : null}
          </>
        ) : null}
        <Field
          label={t('orders.correct.reason')}
          value={reason}
          maxLength={300}
          error={errorOf('reason')}
          onChange={(event) => setReason(event.target.value)}
        />
        <Button type="submit" className="w-full" disabled={correct.isPending || !reason.trim()}>
          {t('orders.correct.submit')}
        </Button>
      </form>
      <RefusalText refusal={refusal} />
      <Button tone="quiet" className="mt-2 w-full" onClick={onClose}>
        {t('common.close')}
      </Button>
    </Dialog>
  );
}
