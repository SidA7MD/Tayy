import { useTranslation } from 'react-i18next';
import { NavLink } from 'react-router';
import { can, useSession } from '@/lib/session';
import { PageHeader } from '@/ui/page-header';

const tabs = [
  { key: 'settings', permission: 'settings.manage' },
  { key: 'windows', permission: 'prices.manage' },
  { key: 'holidays', permission: 'prices.manage' },
] as const;

/** "Contrôle de l'application" in three pages, each with its own address. */
export function ControlHeader() {
  const { t } = useTranslation();
  const { data: session } = useSession();
  return (
    <>
      <PageHeader title={t('sections.appControl')} subtitle={t('control.subtitle')} />
      <nav aria-label={t('sections.appControl')} className="mt-4 flex gap-2">
        {tabs
          .filter((tab) => can(session, tab.permission))
          .map((tab) => (
            <NavLink
              key={tab.key}
              to={`/app-control/${tab.key}`}
              className={({ isActive }) =>
                `rounded-control border px-4 py-2 text-sm ${isActive ? 'border-navy bg-navy text-card' : 'border-line bg-card'}`
              }
            >
              {t(`control.tabs.${tab.key}`)}
            </NavLink>
          ))}
      </nav>
    </>
  );
}
