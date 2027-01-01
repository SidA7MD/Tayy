import { zodResolver } from '@hookform/resolvers/zod';
import { useQueryClient } from '@tanstack/react-query';
import { useForm, useWatch } from 'react-hook-form';
import { useTranslation } from 'react-i18next';
import { z } from 'zod';
import {
  createCategory,
  getListAdminCategoriesQueryKey,
  updateCategory,
} from '@/api/generated/admin-services-and-prices/admin-services-and-prices';
import type { AdminCategory } from '@/api/generated/thiyabiAPI.schemas';
import { showFieldErrors, useFieldText } from '@/lib/form';
import { useRefusal } from '@/lib/refusal';
import { Button, Checkbox, Field, RefusalText, Select } from '@/ui/controls';
import { Dialog } from '@/ui/dialog';

const form = z.object({
  nameFr: z.string().trim().min(1).max(60),
  nameAr: z.string().trim().min(1).max(60),
  code: z.string().regex(/^[a-z][a-z0-9_]{1,39}$/),
  icon: z.string().min(1),
  isActive: z.boolean(),
});
type Values = z.input<typeof form>;

/** The pictures the app knows. Any other name shows the shirt. */
const icons = ['boubou', 'melhfa', 'shirt'];

/** A kind of garment: its names and its picture. Its price comes with a price list. */
export function GarmentDialog({ garment, onClose }: { garment?: AdminCategory; onClose: () => void }) {
  const { t } = useTranslation();
  const queries = useQueryClient();
  const textOf = useFieldText();
  const { refusal, fail, clear } = useRefusal();
  const { register, handleSubmit, setError, setValue, control, formState } = useForm({
    resolver: zodResolver(form),
    mode: 'onTouched',
    defaultValues: {
      nameFr: garment?.name.fr ?? '',
      nameAr: garment?.name.ar ?? '',
      code: garment?.code ?? '',
      icon: garment?.icon ?? 'shirt',
      isActive: garment?.isActive ?? true,
    } satisfies Values,
  });
  const icon = useWatch({ control, name: 'icon' });
  const wrong = (field: keyof Values) => textOf(formState.errors[field]);

  const submit = handleSubmit(async (data) => {
    clear();
    const body = {
      code: data.code,
      name: { fr: data.nameFr, ar: data.nameAr },
      icon: data.icon,
      isActive: data.isActive,
    };
    try {
      await (garment ? updateCategory(garment.id, body) : createCategory(body));
      await queries.invalidateQueries({ queryKey: getListAdminCategoriesQueryKey() });
      onClose();
    } catch (error) {
      fail(error);
      showFieldErrors<Values>(error, setError, { name: 'nameFr' });
    }
  });

  return (
    <Dialog title={garment ? garment.name.fr : t('prices.newGarment')} onClose={onClose}>
      <form className="mt-4 space-y-4" onSubmit={submit} noValidate>
        <Field label={t('common.nameFr')} dir="ltr" error={wrong('nameFr')} {...register('nameFr')} />
        <Field label={t('common.nameAr')} dir="rtl" error={wrong('nameAr')} {...register('nameAr')} />
        <Field label={t('common.code')} dir="ltr" error={wrong('code')} {...register('code')} />
        <Select label={t('prices.icon')} shown value={icon} onChange={(name) => setValue('icon', name)}>
          {[...new Set([...icons, icon])].map((name) => (
            <option key={name} value={name}>
              {t(`prices.icons.${name}`, { defaultValue: name })}
            </option>
          ))}
        </Select>
        <Checkbox label={t('prices.isActive')} {...register('isActive')} />
        {garment ? null : <p className="text-muted text-sm">{t('prices.newGarmentHint')}</p>}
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
