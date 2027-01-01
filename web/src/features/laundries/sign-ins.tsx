import { zodResolver } from '@hookform/resolvers/zod';
import { useMutation, useQueryClient } from '@tanstack/react-query';
import { useState } from 'react';
import { useForm } from 'react-hook-form';
import { useTranslation } from 'react-i18next';
import { z } from 'zod';
import { resetPin } from '@/api/generated/admin-drivers-and-zones/admin-drivers-and-zones';
import {
  createLaundryUser,
  getListLaundryUsersQueryKey,
  useListLaundryUsers,
} from '@/api/generated/admin-laundries/admin-laundries';
import type { AdminLaundry, LaundryUser, NewPin } from '@/api/generated/thiyabiAPI.schemas';
import { PinDialog } from '@/features/drivers/driver-dialog';
import { showFieldErrors, useFieldText } from '@/lib/form';
import { formatPhone } from '@/lib/format';
import { phoneField, toE164 } from '@/lib/phone';
import { useRefusal } from '@/lib/refusal';
import { Badge } from '@/ui/badge';
import { Button, Field, RefusalText } from '@/ui/controls';
import { Dialog } from '@/ui/dialog';
import { Loaded, Sheet } from '@/ui/states';

const form = z.object({ fullName: z.string().trim().min(1).max(120), phone: phoneField });
type Values = z.input<typeof form>;

/** Who signs in to the laundry app: one sign-in for each person, so the history says who counted. */
export function SignIns({ laundry }: { laundry: AdminLaundry }) {
  const { t } = useTranslation();
  const queries = useQueryClient();
  const people = useListLaundryUsers(laundry.id);
  const [adding, setAdding] = useState(false);
  const [asking, setAsking] = useState<LaundryUser>();
  const [pin, setPin] = useState<NewPin & { name: string; phone: string }>();

  const give = (next: NewPin, name: string, phone: string) => {
    setAdding(false);
    setAsking(undefined);
    setPin({ ...next, name, phone });
    void queries.invalidateQueries({ queryKey: getListLaundryUsersQueryKey(laundry.id) });
  };

  return (
    <Sheet>
      <div className="flex flex-wrap items-center gap-2">
        <div className="me-auto">
          <h2 className="font-semibold">{t('laundries.people.title')}</h2>
          <p className="text-muted text-sm">{t('laundries.people.hint')}</p>
        </div>
        {laundry.contractSignedOn ? (
          <Button onClick={() => setAdding(true)}>{t('laundries.people.new')}</Button>
        ) : null}
      </div>
      {laundry.contractSignedOn ? null : (
        <p className="mt-3 rounded-control bg-amber-soft p-3 text-sm">
          {t('laundries.people.contractFirst')}
        </p>
      )}
      <Loaded query={people}>
        {(rows) =>
          rows.length === 0 ? (
            <p className="py-6 text-center text-muted">{t('laundries.people.empty')}</p>
          ) : (
            <ul className="mt-3 divide-y divide-line">
              {rows.map((person) => (
                <li key={person.id} className="flex flex-wrap items-center gap-3 py-3">
                  <div className="me-auto">
                    <p className="font-semibold">
                      <bdi>{person.fullName}</bdi>
                    </p>
                    <a className="text-sm underline" href={`tel:${person.phone}`}>
                      {formatPhone(person.phone)}
                    </a>
                  </div>
                  {person.mustChangePin ? (
                    <Badge tone="amber">{t('laundries.people.notYet')}</Badge>
                  ) : (
                    <Badge tone="green">{t('laundries.people.ready')}</Badge>
                  )}
                  <Button tone="outline" onClick={() => setAsking(person)}>
                    {t('drivers.resetPin')}
                  </Button>
                </li>
              ))}
            </ul>
          )
        }
      </Loaded>
      {adding ? <NewPerson laundryId={laundry.id} onClose={() => setAdding(false)} onPin={give} /> : null}
      {asking ? <ResetPin person={asking} onClose={() => setAsking(undefined)} onPin={give} /> : null}
      {pin ? (
        <PinDialog
          name={pin.name}
          phone={pin.phone}
          pin={pin.temporaryPin}
          onClose={() => setPin(undefined)}
        />
      ) : null}
    </Sheet>
  );
}

function NewPerson({
  laundryId,
  onClose,
  onPin,
}: {
  laundryId: string;
  onClose: () => void;
  onPin: (pin: NewPin, name: string, phone: string) => void;
}) {
  const { t } = useTranslation();
  const textOf = useFieldText();
  const { refusal, fail, clear } = useRefusal();
  const { register, handleSubmit, setError, formState } = useForm({
    resolver: zodResolver(form),
    mode: 'onTouched',
    defaultValues: { fullName: '', phone: '' } satisfies Values,
  });
  const submit = handleSubmit(async (data) => {
    clear();
    try {
      const body = { fullName: data.fullName, phone: toE164(data.phone) };
      onPin(await createLaundryUser(laundryId, body), data.fullName, body.phone);
    } catch (error) {
      fail(error);
      showFieldErrors<Values>(error, setError, {});
    }
  });
  return (
    <Dialog title={t('laundries.people.new')} onClose={onClose}>
      <form className="mt-4 space-y-4" onSubmit={submit} noValidate>
        <Field
          label={t('drivers.columns.name')}
          error={textOf(formState.errors.fullName)}
          {...register('fullName')}
        />
        <Field
          label={t('drivers.columns.phone')}
          type="tel"
          dir="ltr"
          error={textOf(formState.errors.phone)}
          {...register('phone')}
        />
        <RefusalText refusal={refusal} />
        <Button type="submit" className="w-full" disabled={formState.isSubmitting}>
          {t('drivers.create')}
        </Button>
        <Button tone="quiet" className="w-full" onClick={onClose}>
          {t('common.close')}
        </Button>
      </form>
    </Dialog>
  );
}

/** Says what it does before it does it: the phones of this person are signed out. */
function ResetPin({
  person,
  onClose,
  onPin,
}: {
  person: LaundryUser;
  onClose: () => void;
  onPin: (pin: NewPin, name: string, phone: string) => void;
}) {
  const { t } = useTranslation();
  const { refusal, fail, clear } = useRefusal();
  const reset = useMutation({
    mutationFn: () => resetPin(person.id),
    onMutate: clear,
    onSuccess: (pin) => onPin(pin, person.fullName, person.phone),
    onError: fail,
  });
  return (
    <Dialog title={person.fullName} onClose={onClose}>
      <p className="mt-3 text-sm">{t('drivers.resetWarning')}</p>
      <RefusalText refusal={refusal} />
      <Button className="mt-4 w-full" disabled={reset.isPending} onClick={() => reset.mutate()}>
        {t('laundries.people.giveNew')}
      </Button>
      <Button tone="quiet" className="mt-2 w-full" onClick={onClose}>
        {t('common.close')}
      </Button>
    </Dialog>
  );
}
