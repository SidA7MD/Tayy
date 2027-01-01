import type { ReactNode } from 'react';
import { useTranslation } from 'react-i18next';
import { can, useSession } from '@/lib/session';

/** A page, or the refusal when the role lacks its permission. The API refuses anyway. */
export function Allowed({ to, children }: { to: string; children: ReactNode }) {
  const { t } = useTranslation();
  const { data: session } = useSession();
  return can(session, to) ? (
    children
  ) : (
    <p className="rounded-card border border-line bg-card p-6">{t('shell.forbidden')}</p>
  );
}
