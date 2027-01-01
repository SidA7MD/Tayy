import { useTranslation } from 'react-i18next';
import { Link, useNavigate } from 'react-router';
import { useListLaundries } from '@/api/generated/admin-laundries/admin-laundries';
import type { AdminLaundry } from '@/api/generated/thiyabiAPI.schemas';
import { formatMoney, formatPhone, type Locale } from '@/lib/format';
import { Badge, type Tone } from '@/ui/badge';
import { Button } from '@/ui/controls';
import { PageHeader } from '@/ui/page-header';
import { Loaded, Sheet, Table } from '@/ui/states';
import { Load } from './load';

/** Working, or why it gets no orders: paused by us, no longer a partner, or it switched itself off. */
function stateOf(laundry: AdminLaundry): { key: string; tone: Tone } {
  if (laundry.status === 'ended') return { key: 'ended', tone: 'red' };
  if (laundry.status === 'paused') return { key: 'paused', tone: 'orange' };
  return laundry.acceptingJobs ? { key: 'accepting', tone: 'green' } : { key: 'notAccepting', tone: 'amber' };
}

/** "Laveries partenaires": who washes, how much a day, and what we owe them. */
export default function LaundriesPage() {
  const { t, i18n } = useTranslation();
  const navigate = useNavigate();
  const locale = i18n.language as Locale;
  const laundries = useListLaundries({ query: { refetchInterval: 60_000 } });
  return (
    <section>
      <PageHeader title={t('sections.laundries')} subtitle={t('laundries.subtitle')}>
        <Button onClick={() => navigate('/laundries/new')}>{t('laundries.new')}</Button>
      </PageHeader>
      <Sheet>
        <Loaded query={laundries}>
          {(rows) =>
            rows.length === 0 ? (
              <p className="py-8 text-center text-muted">{t('laundries.empty')}</p>
            ) : (
              <Table
                columns={['name', 'phone', 'load', 'owed', 'status'].map((c) => t(`laundries.columns.${c}`))}
              >
                {rows.map((laundry) => {
                  const state = stateOf(laundry);
                  return (
                    <tr key={laundry.id} className="relative border-line border-b hover:bg-page">
                      <td className="py-3 pe-3 font-semibold">
                        <Link to={`/laundries/${laundry.id}`} className="after:absolute after:inset-0">
                          {locale === 'ar' ? laundry.name.ar : laundry.name.fr}
                        </Link>
                      </td>
                      <td className="py-3 pe-3">{formatPhone(laundry.phone)}</td>
                      <td className="py-3 pe-3">
                        <Load load={laundry.load} capacity={laundry.dailyCapacity} />
                      </td>
                      <td className="py-3 pe-3">{formatMoney(laundry.owed, locale)}</td>
                      <td className="py-3">
                        <Badge tone={state.tone}>{t(`laundries.states.${state.key}`)}</Badge>
                      </td>
                    </tr>
                  );
                })}
              </Table>
            )
          }
        </Loaded>
      </Sheet>
    </section>
  );
}
