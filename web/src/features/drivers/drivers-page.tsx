import { useState } from 'react';
import { useTranslation } from 'react-i18next';
import { Link } from 'react-router';
import { useListDrivers } from '@/api/generated/admin-drivers-and-zones/admin-drivers-and-zones';
import type { AdminDriver, NewPin } from '@/api/generated/thiyabiAPI.schemas';
import { formatMoney, formatPhone, type Locale, today } from '@/lib/format';
import { can, useSession } from '@/lib/session';
import { Badge, type Tone } from '@/ui/badge';
import { Button } from '@/ui/controls';
import { Loaded, Sheet, Table } from '@/ui/states';
import { DriverDialog, PinDialog } from './driver-dialog';
import { DriversHeader } from './tabs';

function stateOf(driver: AdminDriver): { key: string; tone: Tone } {
  if (driver.status === 'blocked') return { key: 'blocked', tone: 'red' };
  return driver.onDuty ? { key: 'onDuty', tone: 'green' } : { key: 'offDuty', tone: 'amber' };
}

/** Who drives, in which districts, and the cash each one holds. */
export default function DriversPage() {
  const { t, i18n } = useTranslation();
  const locale = i18n.language as Locale;
  const { data: session } = useSession();
  const drivers = useListDrivers();
  const [open, setOpen] = useState<AdminDriver | 'new'>();
  const [pin, setPin] = useState<NewPin & { name: string; phone: string }>();
  return (
    <section>
      <DriversHeader subtitle={t('drivers.subtitle')}>
        <Button onClick={() => setOpen('new')}>{t('drivers.new')}</Button>
      </DriversHeader>
      <Sheet>
        <Loaded query={drivers}>
          {(rows) =>
            rows.length === 0 ? (
              <p className="py-8 text-center text-muted">{t('drivers.empty')}</p>
            ) : (
              <Table
                columns={['name', 'phone', 'zones', 'cash', 'status', 'round'].map((c) =>
                  t(`drivers.columns.${c}`),
                )}
              >
                {rows.map((driver) => {
                  const state = stateOf(driver);
                  const over = driver.cashOnHand > driver.cashLimit;
                  return (
                    <tr key={driver.id} className="border-line border-b">
                      <td className="py-3 pe-3 font-semibold">
                        <button type="button" className="underline" onClick={() => setOpen(driver)}>
                          <bdi>{driver.fullName}</bdi>
                        </button>
                        <span className="block font-normal text-muted text-xs">
                          <bdi>{[driver.vehicle, driver.plate].filter(Boolean).join(' · ')}</bdi>
                        </span>
                      </td>
                      <td className="py-3 pe-3">
                        <a className="underline" href={`tel:${driver.phone}`}>
                          {formatPhone(driver.phone)}
                        </a>
                      </td>
                      <td className="py-3 pe-3">
                        {driver.zones
                          .map((zone) => (locale === 'ar' ? zone.name.ar : zone.name.fr))
                          .join(', ') || '—'}
                      </td>
                      <td className={`py-3 pe-3 ${over ? 'font-semibold text-red-700' : ''}`}>
                        {formatMoney(driver.cashOnHand, locale)}
                        {over ? (
                          <span className="block text-xs">
                            {t('drivers.overLimit', { limit: formatMoney(driver.cashLimit, locale) })}
                          </span>
                        ) : null}
                      </td>
                      <td className="py-3 pe-3">
                        <Badge tone={state.tone}>{t(`drivers.states.${state.key}`)}</Badge>
                      </td>
                      <td className="py-3">
                        {can(session, 'orders.dispatch') ? (
                          <Link className="underline" to={`/rounds/${driver.id}/${today()}`}>
                            {t('drivers.seeRound')}
                          </Link>
                        ) : null}
                      </td>
                    </tr>
                  );
                })}
              </Table>
            )
          }
        </Loaded>
      </Sheet>
      {open ? (
        <DriverDialog
          driver={open === 'new' ? undefined : open}
          onClose={() => setOpen(undefined)}
          onPin={(next, name, phone) => {
            setOpen(undefined);
            setPin({ ...next, name, phone });
          }}
        />
      ) : null}
      {pin ? (
        <PinDialog
          name={pin.name}
          phone={pin.phone}
          pin={pin.temporaryPin}
          onClose={() => setPin(undefined)}
        />
      ) : null}
    </section>
  );
}
