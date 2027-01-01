import { useState } from 'react';
import { useTranslation } from 'react-i18next';
import {
  useListAdminCategories,
  useListPriceVersions,
} from '@/api/generated/admin-services-and-prices/admin-services-and-prices';
import type { AdminCategory, PriceVersion } from '@/api/generated/thiyabiAPI.schemas';
import { formatDay, formatMoney, formatTime, type Locale } from '@/lib/format';
import { Badge } from '@/ui/badge';
import { Button } from '@/ui/controls';
import { PageHeader } from '@/ui/page-header';
import { Loaded, Sheet, Table } from '@/ui/states';
import { GarmentDialog } from './garment-dialog';
import { PublishDialog } from './publish-dialog';

/** "Services et prix": one line per garment, then the lists of prices, past and to come. */
export default function PricesPage() {
  const { t, i18n } = useTranslation();
  const locale = i18n.language as Locale;
  const categories = useListAdminCategories();
  const versions = useListPriceVersions();
  const [garment, setGarment] = useState<AdminCategory | 'new'>();
  const [publishing, setPublishing] = useState(false);

  return (
    <section>
      <PageHeader title={t('sections.prices')} subtitle={t('prices.subtitle')}>
        <Button tone="outline" onClick={() => setGarment('new')}>
          {t('prices.newGarment')}
        </Button>
        <Button disabled={!categories.data} onClick={() => setPublishing(true)}>
          {t('prices.change')}
        </Button>
      </PageHeader>
      <Sheet>
        <Loaded query={categories}>
          {(rows) => (
            <Table
              columns={['nameFr', 'nameAr', 'customer', 'laundry', 'margin', 'state'].map((c) =>
                t(`prices.columns.${c}`),
              )}
            >
              {rows.map((row) => {
                const priced = row.customerPrice > 0 || row.laundryPrice > 0;
                const money = (amount: number) => (priced ? formatMoney(amount, locale) : '—');
                return (
                  <tr key={row.id} className="relative border-line border-b hover:bg-page">
                    <td className="py-3 pe-3 font-semibold">
                      <button
                        type="button"
                        className="after:absolute after:inset-0"
                        onClick={() => setGarment(row)}
                      >
                        {row.name.fr}
                      </button>
                    </td>
                    <td className="py-3 pe-3">
                      <bdi>{row.name.ar}</bdi>
                    </td>
                    <td className="py-3 pe-3">{money(row.customerPrice)}</td>
                    <td className="py-3 pe-3">{money(row.laundryPrice)}</td>
                    <td className="py-3 pe-3">{money(row.customerPrice - row.laundryPrice)}</td>
                    <td className="py-3">
                      {!row.isActive ? (
                        <Badge tone="orange">{t('prices.states.off')}</Badge>
                      ) : priced ? (
                        <Badge tone="green">{t('prices.states.on')}</Badge>
                      ) : (
                        <Badge tone="red">{t('prices.states.noPrice')}</Badge>
                      )}
                    </td>
                  </tr>
                );
              })}
            </Table>
          )}
        </Loaded>
      </Sheet>
      <Sheet>
        <h2 className="mb-2 font-semibold">{t('prices.history')}</h2>
        <Loaded query={versions}>
          {(lists) => <Versions lists={lists} categories={categories.data ?? []} locale={locale} />}
        </Loaded>
      </Sheet>
      {garment ? (
        <GarmentDialog
          garment={garment === 'new' ? undefined : garment}
          onClose={() => setGarment(undefined)}
        />
      ) : null}
      {publishing && categories.data ? (
        <PublishDialog
          categories={categories.data.filter((c) => c.isActive)}
          onClose={() => setPublishing(false)}
        />
      ) : null}
    </section>
  );
}

/** Newest first. The first that has started is the one in force. */
function Versions({
  lists,
  categories,
  locale,
}: {
  lists: PriceVersion[];
  categories: AdminCategory[];
  locale: Locale;
}) {
  const { t } = useTranslation();
  const now = Date.now();
  const current = lists.find((list) => Date.parse(list.effectiveFrom) <= now);
  return (
    <ul className="divide-y divide-line text-sm">
      {lists.map((list) => (
        <li key={list.id} className="py-3">
          <p className="flex flex-wrap items-center gap-2 font-medium">
            {formatDay(list.effectiveFrom, locale)}, {formatTime(list.effectiveFrom, locale)}
            {list === current ? <Badge tone="green">{t('prices.inForce')}</Badge> : null}
            {Date.parse(list.effectiveFrom) > now ? <Badge tone="amber">{t('prices.toCome')}</Badge> : null}
          </p>
          {list.note ? (
            <p>
              <bdi>{list.note}</bdi>
            </p>
          ) : null}
          <p className="text-muted">
            {list.prices
              .map((price) => {
                const name = categories.find((category) => category.id === price.categoryId)?.name;
                return `${(locale === 'ar' ? name?.ar : name?.fr) ?? '?'} ${price.customerPrice} / ${price.laundryPrice}`;
              })
              .join(' · ')}
          </p>
        </li>
      ))}
    </ul>
  );
}
