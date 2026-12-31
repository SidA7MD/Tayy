import type { FieldValues, Path, UseFormSetError } from 'react-hook-form';
import { useTranslation } from 'react-i18next';
import { ApiError } from '@/api/http';

/**
 * Puts each message of a 400 on its field, and the focus on the first. `places` names the fields of the form that
 * have another name in the API.
 */
export function showFieldErrors<T extends FieldValues>(
  error: unknown,
  setError: UseFormSetError<T>,
  places: Record<string, Path<T>> = {},
) {
  if (!(error instanceof ApiError)) return;
  Object.entries(error.fields ?? {}).forEach(([field, codes], i) => {
    setError(places[field] ?? (field as Path<T>), { type: codes[0] }, { shouldFocus: i === 0 });
  });
}

/** What is wrong with a field, in words. Codes of the API such as "between:1-7" carry their limit. */
export function useFieldText() {
  const { t } = useTranslation();
  return (error?: { type?: unknown }) => {
    if (!error) return undefined;
    const [name, ...value] = String(error.type).split(':');
    return t(`fields.${name}`, {
      value: value.join(':').replace('-', ' – '),
      defaultValue: t('fields.wrong'),
    });
  };
}
