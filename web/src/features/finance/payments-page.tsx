import { useMutation, useQueryClient } from '@tanstack/react-query';
import { useState } from 'react';
import { useTranslation } from 'react-i18next';
import { Link } from 'react-router';
import { checkPayment, useListPayments } from '@/api/generated/admin-finance/admin-finance';
import type { AdminPayment, ListPaymentsStatus } from '@/api/generated/thiyabiAPI.schemas';
import { formatDay, formatMoney, type Locale } from '@/lib/format';
import { useIdempotency } from '@/lib/idempotency';
import { useRefusal } from '@/lib/refusal';
import { Badge, type Tone } from '@/ui/badge';
import { Button, Field, RefusalText, Select } from '@/ui/controls';
import { Dialog } from '@/ui/dialog';
import { Loaded, Sheet, Table } from '@/ui/states';
import { RefundDialog } from './refund-dialog';
import { FinanceHeader } from './tabs';

const states = ['pending', 'confirmed', 'failed', 'refunded'] as const;
const tones: Record<string, Tone> = { pending: 'amber', confirmed: 'green', failed: 'red', refunded: 'blue' };

/** Bankily transfers to compare with the statement, and every other payment. */
export default function PaymentsPage() {
  const { t, i18n } = useTranslation();
  const locale = i18n.language as Locale;
  const [status, setStatus] = useState<ListPaymentsStatus>('pending');
  const payments = useListPayments({ status, limit: 100 });
  const [checking, setChecking] = useState<{ payment: AdminPayment; found: boolean }>();
  const [refunding, setRefunding] = useState<AdminPayment>();
  return (
    <section>
      <FinanceHeader subtitle={t('finance.payments.subtitle')} />
      <Sheet>
        <Select
          label={t('finance.payments.columns.status')}
          value={status}
          onChange={(value) => setStatus(value as ListPaymentsStatus)}
        >
          {states.map((state) => (
            <option key={state} value={state}>
              {t(`finance.payments.states.${state}`)}
            </option>
          ))}
        </Select>
        <Loaded query={payments}>
          {(page) =>
            page.items.length === 0 ? (
              <p className="py-8 text-center text-muted">
                {t(status === 'pending' ? 'finance.payments.nothingToCheck' : 'finance.payments.empty')}
              </p>
            ) : (
              <Table
                columns={['order', 'customer', 'method', 'amount', 'reference', 'status', 'action'].map((c) =>
                  t(`finance.payments.columns.${c}`),
                )}
              >
                {page.items.map((payment) => (
                  <tr key={payment.id} className="border-line border-b">
                    <td className="py-3 pe-3 font-semibold">
                      <Link dir="ltr" className="underline" to={`/orders?order=${payment.orderCode}`}>
                        {payment.orderCode}
                      </Link>
                      <span className="block font-normal text-muted text-xs">
                        {formatDay(payment.createdAt, locale)}
                      </span>
                    </td>
                    <td className="py-3 pe-3">
                      <bdi>{payment.customer}</bdi>
                    </td>
                    <td className="py-3 pe-3">
                      {t(`finance.payments.methods.${payment.method}_${payment.channel}`)}
                    </td>
                    <td className="py-3 pe-3 font-semibold">{formatMoney(payment.amount, locale)}</td>
                    <td className="py-3 pe-3">
                      <bdi>{payment.reference ?? '—'}</bdi>
                    </td>
                    <td className="py-3 pe-3">
                      <Badge tone={tones[payment.status] ?? 'amber'}>
                        {t(`finance.payments.states.${payment.status}`)}
                      </Badge>
                    </td>
                    <td className="py-3">
                      {payment.status === 'pending' ? (
                        <div className="flex gap-2">
                          <Button tone="outline" onClick={() => setChecking({ payment, found: true })}>
                            {t('finance.payments.found')}
                          </Button>
                          <Button tone="quiet" onClick={() => setChecking({ payment, found: false })}>
                            {t('finance.payments.notFound')}
                          </Button>
                        </div>
                      ) : payment.status === 'confirmed' ? (
                        <Button tone="quiet" className="ps-0" onClick={() => setRefunding(payment)}>
                          {t('finance.refund.button')}
                        </Button>
                      ) : null}
                    </td>
                  </tr>
                ))}
              </Table>
            )
          }
        </Loaded>
      </Sheet>
      {checking ? <CheckDialog {...checking} onClose={() => setChecking(undefined)} /> : null}
      {refunding ? (
        <RefundDialog
          paymentId={refunding.id}
          orderCode={refunding.orderCode}
          paid={refunding.amount}
          onClose={() => setRefunding(undefined)}
        />
      ) : null}
    </section>
  );
}

function CheckDialog({
  payment,
  found,
  onClose,
}: {
  payment: AdminPayment;
  found: boolean;
  onClose: () => void;
}) {
  const { t, i18n } = useTranslation();
  const queries = useQueryClient();
  const idempotency = useIdempotency();
  const { refusal, fail, clear } = useRefusal();
  const [note, setNote] = useState('');
  const check = useMutation({
    mutationFn: () => {
      const body = { found, note: note.trim() || null };
      return checkPayment(payment.id, body, { headers: idempotency.headers(body) });
    },
    onMutate: clear,
    onSuccess: () => {
      onClose();
      return queries.invalidateQueries();
    },
    onError: fail,
  });
  const key = found ? 'found' : 'notFound';
  return (
    <Dialog title={t(`finance.payments.${key}Title`)} onClose={onClose}>
      <p className="mt-3 text-sm">
        {t(`finance.payments.${key}Hint`, {
          code: payment.orderCode,
          amount: formatMoney(payment.amount, i18n.language as Locale),
          reference: payment.reference ?? '—',
        })}
      </p>
      <form
        className="mt-4 space-y-4"
        onSubmit={(event) => {
          event.preventDefault();
          check.mutate();
        }}
      >
        <Field
          label={t('finance.payments.note')}
          maxLength={300}
          value={note}
          onChange={(event) => setNote(event.target.value)}
        />
        <RefusalText refusal={refusal} />
        <Button type="submit" className="w-full" disabled={check.isPending}>
          {t(`finance.payments.${key}Confirm`)}
        </Button>
        <Button tone="quiet" className="w-full" onClick={onClose}>
          {t('common.close')}
        </Button>
      </form>
    </Dialog>
  );
}
