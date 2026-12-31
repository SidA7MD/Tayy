import type { ReactNode } from 'react';
import { useTranslation } from 'react-i18next';
import { Button } from './controls';

/** The title of a section, what it is for, and the language button at the end, as in the design. */
export function PageHeader({
  title,
  subtitle,
  children,
}: {
  title: string;
  subtitle?: string;
  children?: ReactNode;
}) {
  const { t, i18n } = useTranslation();
  return (
    <header className="flex flex-wrap items-center gap-2">
      <div className="me-auto">
        <h1 className="font-semibold text-2xl">{title}</h1>
        {subtitle ? <p className="text-muted text-sm">{subtitle}</p> : null}
      </div>
      {children}
      <Button tone="outline" onClick={() => void i18n.changeLanguage(i18n.language === 'ar' ? 'fr' : 'ar')}>
        {t('common.otherLanguage')}
      </Button>
    </header>
  );
}
