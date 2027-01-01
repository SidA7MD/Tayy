import { useMutation } from '@tanstack/react-query';
import { useState } from 'react';
import { useTranslation } from 'react-i18next';
import { cancelAdminOrder, updateAdminOrder } from '@/api/generated/admin-orders/admin-orders';
import type { AdminOrder } from '@/api/generated/thiyabiAPI.schemas';
import { ApiError } from '@/api/http';
import { useIdempotency } from '@/lib/idempotency';
import { useRefusal } from '@/lib/refusal';
import { Button, Field, RefusalText } from '@/ui/controls';
import { Dialog } from '@/ui/dialog';
import { WindowSelect } from './window-select';

/** "Modifier ou annuler": the window and the note for the driver, or the end of the order with a reason. */
export function EditDialog({
  order,
  onChanged,
  onStale,
  onClose,
}: {
  order: AdminOrder;
  onChanged: (order: AdminOrder) => void;
  onStale: () => void;
  onClose: () => void;
}) {
  const { t } = useTranslation();
  const idempotency = useIdempotency();
  const { refusal, fail, clear } = useRefusal();
  const [note, setNote] = useState(order.address.driverNote ?? '');
  const [slotId, setSlotId] = useState(order.pickup.id);
  const [reason, setReason] = useState('');
  const [reasonMissing, setReasonMissing] = useState(false);
  const onError = (error: unknown) => {
    if (error instanceof ApiError && error.code === 'version_conflict') onStale();
    fail(error);
  };

  const save = useMutation({
    mutationFn: () =>
      updateAdminOrder(
        order.id,
        { slotId: slotId === order.pickup.id ? undefined : slotId, driverNote: note.trim() || null },
        { headers: { 'If-Match': order.version } },
      ),
    onMutate: clear,
    onSuccess: onChanged,
    onError,
  });
  const cancel = useMutation({
    mutationFn: () => {
      const body = { reason: reason.trim() };
      return cancelAdminOrder(order.id, body, { headers: idempotency.headers(body) });
    },
    onMutate: clear,
    onSuccess: onChanged,
    onError,
  });
  const busy = save.isPending || cancel.isPending;

  return (
    <Dialog title={t('orders.edit.title', { code: order.code })} onClose={onClose}>
      {order.actions.includes('edit') ? (
        <form
          className="mt-4 space-y-4"
          onSubmit={(event) => {
            event.preventDefault();
            save.mutate();
          }}
        >
          <WindowSelect
            value={slotId}
            onChange={setSlotId}
            current={order.pickup}
            error={refusal?.fields.slotId ? t('orders.new.wrong.slotId') : undefined}
          />
          <Field
            label={t('orders.edit.driverNote')}
            value={note}
            maxLength={200}
            onChange={(event) => setNote(event.target.value)}
          />
          <Button type="submit" className="w-full" disabled={busy}>
            {t('orders.edit.save')}
          </Button>
        </form>
      ) : null}
      {order.actions.includes('cancel') ? (
        <form
          className="mt-6 border-line border-t pt-4"
          onSubmit={(event) => {
            event.preventDefault();
            setReasonMissing(!reason.trim());
            if (reason.trim()) cancel.mutate();
          }}
        >
          <Field
            label={t('orders.edit.reason')}
            value={reason}
            maxLength={300}
            error={reasonMissing && !reason.trim() ? t('signIn.required') : undefined}
            onChange={(event) => setReason(event.target.value)}
          />
          <Button type="submit" tone="outline" className="mt-3 w-full" disabled={busy}>
            {t('orders.edit.cancel', { code: order.code })}
          </Button>
        </form>
      ) : null}
      <RefusalText refusal={refusal} />
      <Button tone="quiet" className="mt-3 w-full" onClick={onClose}>
        {t('common.close')}
      </Button>
    </Dialog>
  );
}
