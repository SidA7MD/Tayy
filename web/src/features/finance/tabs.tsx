import type { ReactNode } from 'react';
import { useTranslation } from 'react-i18next';
import { NavLink } from 'react-router';
import { useListHandovers, useListPayments } from '@/api/generated/admin-finance/admin-finance';
import { PageHeader } from '@/ui/page-header';

const tabs = ['finance', 'handovers', 'payouts', 'payments'] as const;

/** "Finances" in four pages, each with its own address, and how much waits for someone. */
export function FinanceHeader({ subtitle, children }: { subtitle: string; children?: ReactNode }) {
  const { t } = useTranslation();
  const handovers = useListHandovers({ status: 'declared' });
  const payments = useListPayments({ status: 'pending', limit: 100 });
  const waiting: Partial<Record<(typeof tabs)[number], number>> = {
    handovers: handovers.data?.length,
    payments: payments.data?.items.length,
  };
  return (
    <>
      <PageHeader title={t('sections.finance')} subtitle={subtitle}>
        {children}
      </PageHeader>
      <nav aria-label={t('sections.finance')} className="mt-4 flex flex-wrap gap-2">
        {tabs.map((tab) => (
          <NavLink
            key={tab}
            to={`/${tab}`}
            className={({ isActive }) =>
              `flex items-center gap-2 rounded-control border px-4 py-2 text-sm ${isActive ? 'border-navy bg-navy text-card' : 'border-line bg-card'}`
            }
          >
            {t(`finance.tabs.${tab}`)}
            {waiting[tab] ? (
              <span className="grid h-5 min-w-5 place-items-center rounded-full bg-amber px-1.5 font-semibold text-navy text-xs">
                {waiting[tab]}
              </span>
            ) : null}
          </NavLink>
        ))}
      </nav>
    </>
  );
}
