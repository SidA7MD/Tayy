import type { AdminOrderRow } from '@/api/generated/thiyabiAPI.schemas';
import type { Tone } from '@/ui/badge';

type Status = AdminOrderRow['status'];

/** The main path, in order (docs/02-product.md, "Life of an order"). Cancelled is not on it. */
export const mainPath = [
  'placed',
  'dispatched',
  'pickup_en_route',
  'picked_up',
  'at_laundry',
  'washing',
  'ready',
  'out_for_delivery',
  'delivered',
] as const satisfies Status[];

const tones: Record<Status, Tone> = {
  placed: 'amber',
  dispatched: 'orange',
  pickup_en_route: 'orange',
  picked_up: 'orange',
  at_laundry: 'blue',
  washing: 'blue',
  ready: 'green',
  out_for_delivery: 'orange',
  delivered: 'green',
  cancelled: 'orange',
};

/** The words and the color of an order. A problem hides the state, because it is what to look at first. */
export function badgeOf(order: {
  status: Status;
  onHold: boolean;
  lateReason?: AdminOrderRow['lateReason'];
}): { key: string; tone: Tone } {
  if (order.onHold) return { key: 'orders.status.on_hold', tone: 'red' };
  if (order.lateReason === 'no_driver') return { key: 'orders.status.no_driver', tone: 'red' };
  return { key: `orders.status.${order.status}`, tone: tones[order.status] ?? 'amber' };
}

/** The states behind each filter of the table: the words of the design, not the ten states of the API. */
export const filters = {
  toSend: 'placed',
  onTheWay: 'dispatched,pickup_en_route,picked_up',
  washing: 'at_laundry,washing',
  ready: 'ready',
  delivery: 'out_for_delivery',
  delivered: 'delivered',
  cancelled: 'cancelled',
  late: 'late',
  onHold: 'on_hold',
} as const;
