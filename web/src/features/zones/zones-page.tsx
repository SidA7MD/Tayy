import { zodResolver } from '@hookform/resolvers/zod';
import { useQueryClient } from '@tanstack/react-query';
import { useState } from 'react';
import { useForm } from 'react-hook-form';
import { useTranslation } from 'react-i18next';
import { z } from 'zod';
import {
  createZone,
  getListAdminZonesQueryKey,
  updateZone,
  useListAdminZones,
} from '@/api/generated/admin-drivers-and-zones/admin-drivers-and-zones';
import type { Zone, ZoneInput } from '@/api/generated/tayyAPI.schemas';
import { showFieldErrors, useFieldText } from '@/lib/form';
import { useRefusal } from '@/lib/refusal';
import { Badge } from '@/ui/badge';
import { Button, Checkbox, Field, RefusalText, TextArea } from '@/ui/controls';
import { Dialog } from '@/ui/dialog';
import { PageHeader } from '@/ui/page-header';
import { Loaded, Sheet, Table } from '@/ui/states';
import { outlineOf } from './outline';

/** "Livreurs et zones": the districts we serve. The drivers join them in phase 3. */
export default function ZonesPage() {
  const { t } = useTranslation();
  const zones = useListAdminZones();
  const [open, setOpen] = useState<Zone | 'new'>();
  return (
    <section>
      <PageHeader title={t('sections.drivers')} subtitle={t('zones.subtitle')}>
        <Button onClick={() => setOpen('new')}>{t('zones.new')}</Button>
      </PageHeader>
      <Sheet>
        <Loaded query={zones}>
          {(rows) => (
            <Table columns={[t('common.nameFr'), t('common.nameAr'), t('zones.state')]}>
              {rows.map((zone) => (
                <tr key={zone.id} className="relative border-line border-b hover:bg-page">
                  <td className="py-3 pe-3 font-semibold">
                    <button
                      type="button"
                      className="after:absolute after:inset-0"
                      onClick={() => setOpen(zone)}
                    >
                      {zone.name.fr}
                    </button>
                  </td>
                  <td className="py-3 pe-3">
                    <bdi>{zone.name.ar}</bdi>
                  </td>
                  <td className="py-3">
                    <Badge tone={zone.isOpen ? 'green' : 'amber'}>
                      {t(zone.isOpen ? 'zones.open' : 'zones.closed')}
                    </Badge>
                  </td>
                </tr>
              ))}
            </Table>
          )}
        </Loaded>
      </Sheet>
      <p className="mt-4 text-muted text-sm">{t('zones.driversLater')}</p>
      {open ? (
        <ZoneDialog zone={open === 'new' ? undefined : open} onClose={() => setOpen(undefined)} />
      ) : null}
    </section>
  );
}

const form = z.object({
  nameFr: z.string().trim().min(1).max(60),
  nameAr: z.string().trim().min(1).max(60),
  code: z.string().regex(/^[a-z][a-z0-9_]{1,39}$/),
  isOpen: z.boolean(),
  area: z.string().refine((text) => !text.trim() || outlineOf(text) !== undefined),
});
type Values = z.input<typeof form>;

function ZoneDialog({ zone, onClose }: { zone?: Zone; onClose: () => void }) {
  const { t } = useTranslation();
  const queries = useQueryClient();
  const textOf = useFieldText();
  const { refusal, fail, clear } = useRefusal();
  const { register, handleSubmit, setError, formState } = useForm({
    resolver: zodResolver(form),
    mode: 'onTouched',
    defaultValues: {
      nameFr: zone?.name.fr ?? '',
      nameAr: zone?.name.ar ?? '',
      code: zone?.code ?? '',
      isOpen: zone?.isOpen ?? false,
      area: '',
    } satisfies Values,
  });
  const wrong = (field: keyof Values) => textOf(formState.errors[field]);

  const submit = handleSubmit(async (data) => {
    clear();
    const body: ZoneInput = {
      code: data.code,
      name: { fr: data.nameFr, ar: data.nameAr },
      isOpen: data.isOpen,
      area: outlineOf(data.area) as ZoneInput['area'],
    };
    try {
      await (zone ? updateZone(zone.id, body) : createZone(body));
      await queries.invalidateQueries({ queryKey: getListAdminZonesQueryKey() });
      onClose();
    } catch (error) {
      fail(error);
      showFieldErrors<Values>(error, setError, { name: 'nameFr' });
    }
  });

  return (
    <Dialog title={zone ? zone.name.fr : t('zones.new')} onClose={onClose}>
      <form className="mt-4 space-y-4" onSubmit={submit} noValidate>
        <Field label={t('common.nameFr')} dir="ltr" error={wrong('nameFr')} {...register('nameFr')} />
        <Field label={t('common.nameAr')} dir="rtl" error={wrong('nameAr')} {...register('nameAr')} />
        <Field
          label={t('common.code')}
          dir="ltr"
          placeholder="tevragh_zeina"
          error={wrong('code')}
          {...register('code')}
        />
        <div>
          <TextArea
            label={t('zones.outline')}
            dir="ltr"
            rows={4}
            error={wrong('area')}
            {...register('area')}
          />
          <p className="mt-1 text-muted text-xs">
            {t('zones.outlineHint')}{' '}
            <a
              className="underline"
              href="https://geojson.io/#map=13/18.12/-15.95"
              target="_blank"
              rel="noreferrer"
            >
              geojson.io
            </a>
            {zone ? ` ${t('zones.outlineKeep')}` : ''}
          </p>
        </div>
        <Checkbox label={t('zones.isOpen')} {...register('isOpen')} />
        <RefusalText refusal={refusal} />
        <Button type="submit" className="w-full" disabled={formState.isSubmitting}>
          {t('common.save')}
        </Button>
        <Button tone="quiet" className="w-full" onClick={onClose}>
          {t('common.close')}
        </Button>
      </form>
    </Dialog>
  );
}
