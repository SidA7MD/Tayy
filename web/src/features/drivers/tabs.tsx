import type { ReactNode } from 'react';
import { useTranslation } from 'react-i18next';
import { NavLink } from 'react-router';
import { PageHeader } from '@/ui/page-header';

const tabs = ['drivers', 'zones'] as const;

/** "Livreurs et zones" in two pages, each with its own address. */
export function DriversHeader({ subtitle, children }: { subtitle: string; children?: ReactNode }) {
  const { t } = useTranslation();
  return (
    <>
      <PageHeader title={t('sections.drivers')} subtitle={subtitle}>
        {children}
      </PageHeader>
      <nav aria-label={t('sections.drivers')} className="mt-4 flex gap-2">
        {tabs.map((tab) => (
          <NavLink
            key={tab}
            to={`/${tab}`}
            className={({ isActive }) =>
              `rounded-control border px-4 py-2 text-sm ${isActive ? 'border-navy bg-navy text-card' : 'border-line bg-card'}`
            }
          >
            {t(`drivers.tabs.${tab}`)}
          </NavLink>
        ))}
      </nav>
    </>
  );
}
