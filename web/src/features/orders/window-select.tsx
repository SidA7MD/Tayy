import type { ReactNode } from 'react';
import { useTranslation } from 'react-i18next';
import { useListAdminSlots } from '@/api/generated/admin-orders/admin-orders';
import type { Slot } from '@/api/generated/thiyabiAPI.schemas';
import { formatDay, formatWindow, type Locale } from '@/lib/format';
import { Select } from '@/ui/controls';

/** The coming pickup windows, by day. One that takes no booking stays in the list, and says why. */
export function WindowSelect({
  value,
  onChange,
  error,
  current,
}: {
  value: string;
  onChange: (slotId: string) => void;
  error?: ReactNode;
  /** The window an order already has: it can stay, even when it is full. */
  current?: Slot;
}) {
  const { t, i18n } = useTranslation();
  const locale = i18n.language as Locale;
  const days = useListAdminSlots();
  const known = days.data?.some((day) => day.slots.some((slot) => slot.id === current?.id));
  const nameOf = (slot: Slot) =>
    `${formatDay(slot.from, locale)} · ${formatWindow(slot.from, slot.to, locale)}`;
  return (
    <Select
      label={t('orders.new.window')}
      shown
      value={value}
      onChange={onChange}
      error={days.error ? t('errors.unknown') : error}
    >
      {current ? null : <option value="">{t('orders.new.choose')}</option>}
      {current && !known ? <option value={current.id}>{nameOf(current)}</option> : null}
      {days.data?.flatMap((day) =>
        day.slots
          .filter((slot) => slot.state !== 'past' || slot.id === current?.id)
          .map((slot) => (
            <option key={slot.id} value={slot.id} disabled={slot.state !== 'open' && slot.id !== current?.id}>
              {nameOf(slot)}
              {slot.state === 'open' || slot.id === current?.id ? '' : ` · ${t(`orders.new.${slot.state}`)}`}
            </option>
          )),
      )}
    </Select>
  );
}
