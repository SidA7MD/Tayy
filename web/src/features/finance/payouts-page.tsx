import { useMutation, useQueryClient } from '@tanstack/react-query';
import { useState } from 'react';
import { useTranslation } from 'react-i18next';
import {
  markPayoutPaid,
  preparePayouts,
  useListAdminPayouts,
} from '@/api/generated/admin-finance/admin-finance';
import type { Payout } from '@/api/generated/thiyabiAPI.schemas';
import { formatDay, formatMoney, formatPhone, type Locale } from '@/lib/format';
import { useIdempotency } from '@/lib/idempotency';
import { useRefusal } from '@/lib/refusal';
import { Badge } from '@/ui/badge';
import { Button, Field, RefusalText } from '@/ui/controls';
import { Dialog } from '@/ui/dialog';
import { Loaded, Sheet, Table } from '@/ui/states';
import { lastCutoff } from './cutoff';
import { FinanceHeader } from './tabs';

/** Every Thursday: prepare, send with Bankily, paste the reference. */
export default function PayoutsPage() {
  const { t, i18n } = useTranslation();
  const locale = i18n.language as Locale;
  const queries = useQueryClient();
  const payouts = useListAdminPayouts({ limit: 100 });
  const idempotency = useIdempotency();
  const { refusal, fail, clear } = useRefusal();
  const [paying, setPaying] = useState<Payout>();
  const cutoffAt = lastCutoff();
  const prepare = useMutation({
    mutationFn: () => preparePayouts({ cutoffAt }, { headers: idempotency.headers(cutoffAt) }),
    onMutate: clear,
    onSettled: () => idempotency.done(), // an order that left late may join: asking again is a new question
    onSuccess: () => queries.invalidateQueries(),
    onError: fail,
  });
  // The last moment that counts is a minute before the cutoff: "mercredi 30 décembre", not Thursday.
  const until = formatDay(new Date(Date.parse(cutoffAt) - 60_000).toISOString(), locale);
  return (
    <section>
      <FinanceHeader subtitle={t('finance.payouts.subtitle')}>
        <Button disabled={prepare.isPending} onClick={() => prepare.mutate()}>
          {t('finance.payouts.prepare')}
        </Button>
      </FinanceHeader>
      <p className="mt-4 text-muted text-sm">{t('finance.payouts.hint', { day: until })}</p>
      <RefusalText refusal={refusal} />
      <Sheet>
        <Loaded query={payouts}>
          {(page) =>
            page.items.length === 0 ? (
              <p className="py-8 text-center text-muted">{t('finance.payouts.empty')}</p>
            ) : (
              <Table
                columns={['laundry', 'until', 'orders', 'amount', 'status', 'reference'].map((c) =>
                  t(`finance.payouts.columns.${c}`),
                )}
              >
                {page.items.map((payout) => (
                  <tr key={payout.id} className="border-line border-b">
                    <td className="py-3 pe-3 font-semibold">
                      <bdi>{payout.laundryName}</bdi>
                    </td>
                    <td className="py-3 pe-3">
                      {formatDay(new Date(Date.parse(payout.cutoffAt) - 60_000).toISOString(), locale)}
                    </td>
                    <td className="py-3 pe-3">{payout.orders}</td>
                    <td className="py-3 pe-3 font-semibold">{formatMoney(payout.amount, locale)}</td>
                    <td className="py-3 pe-3">
                      <Badge tone={payout.status === 'paid' ? 'green' : 'amber'}>
                        {t(`finance.payouts.states.${payout.status}`)}
                      </Badge>
                    </td>
                    <td className="py-3">
                      {payout.status === 'paid' ? (
                        <bdi>{payout.reference}</bdi>
                      ) : (
                        <Button tone="outline" onClick={() => setPaying(payout)}>
                          {t('finance.payouts.pay')}
                        </Button>
                      )}
                    </td>
                  </tr>
                ))}
              </Table>
            )
          }
        </Loaded>
      </Sheet>
      {paying ? <PayDialog payout={paying} onClose={() => setPaying(undefined)} /> : null}
    </section>
  );
}

function PayDialog({ payout, onClose }: { payout: Payout; onClose: () => void }) {
  const { t, i18n } = useTranslation();
  const queries = useQueryClient();
  const idempotency = useIdempotency();
  const { refusal, fail, clear } = useRefusal();
  const [reference, setReference] = useState('');
  const pay = useMutation({
    mutationFn: () => {
      const body = { reference: reference.trim() };
      return markPayoutPaid(payout.id, body, { headers: idempotency.headers(body) });
    },
    onMutate: clear,
    onSuccess: () => {
      onClose();
      return queries.invalidateQueries();
    },
    onError: fail,
  });
  return (
    <Dialog title={t('finance.payouts.payTitle', { name: payout.laundryName })} onClose={onClose}>
      <p className="mt-3 flex items-center justify-between rounded-control bg-navy px-4 py-3 text-card">
        {t('finance.payouts.send')}
        <span className="font-bold text-amber text-xl">
          {formatMoney(payout.amount, i18n.language as Locale)}
        </span>
      </p>
      <p className="mt-3 text-sm">
        {payout.payoutPhone ? (
          <>
            {t('finance.payouts.to')} <strong>{formatPhone(payout.payoutPhone)}</strong>
          </>
        ) : (
          <span className="text-red-700">{t('finance.payouts.noPhone')}</span>
        )}
      </p>
      <form
        className="mt-4 space-y-4"
        onSubmit={(event) => {
          event.preventDefault();
          pay.mutate();
        }}
      >
        <Field
          label={t('finance.payouts.columns.reference')}
          dir="ltr"
          maxLength={60}
          value={reference}
          onChange={(event) => setReference(event.target.value)}
        />
        <RefusalText refusal={refusal} />
        <Button type="submit" className="w-full" disabled={reference.trim() === '' || pay.isPending}>
          {t('finance.payouts.paid')}
        </Button>
        <Button tone="quiet" className="w-full" onClick={onClose}>
          {t('common.close')}
        </Button>
      </form>
    </Dialog>
  );
}
