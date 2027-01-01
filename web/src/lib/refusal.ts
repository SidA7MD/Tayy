import { useState } from 'react';
import { useTranslation } from 'react-i18next';
import { ApiError } from '@/api/http';

export type Refusal = { message: string; traceId?: string; fields: Record<string, string[]> };

/** The message for a refusal: the API's code, translated. Anything unexpected shows its trace id. */
export function useRefusal() {
  const { t } = useTranslation();
  const [refusal, setRefusal] = useState<Refusal>();
  const fail = (error: unknown) => {
    const api = error instanceof ApiError ? error : undefined;
    const known = api ? t(`errors.${api.code}`, { defaultValue: '' }) : '';
    setRefusal({
      message: known || t('errors.unknown'),
      traceId: known ? undefined : api?.traceId,
      fields: api?.fields ?? {},
    });
  };
  return { refusal, fail, clear: () => setRefusal(undefined) };
}
