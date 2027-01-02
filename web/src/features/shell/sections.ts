/**
 * The sidebar entries of the design, in its order, with the evening first (docs/04-web.md, "Routes"). An entry shows only when the
 * role has its permission and once its `phase` is built.
 */
export const sections = [
  { key: 'dashboard', path: '/dashboard', permission: 'orders.read', phase: 6 },
  { key: 'evening', path: '/evening', permission: 'orders.dispatch', phase: 5 },
  { key: 'orders', path: '/orders', permission: 'orders.read', phase: 2 },
  { key: 'laundries', path: '/laundries', permission: 'partners.manage', phase: 2 },
  { key: 'prices', path: '/prices', permission: 'prices.manage', phase: 2 },
  { key: 'appControl', path: '/app-control/plan', permission: 'settings.manage', phase: 2 },
  { key: 'drivers', path: '/drivers', permission: 'partners.manage', phase: 3 },
  { key: 'finance', path: '/finance', permission: 'finance.confirm', phase: 5 },
  { key: 'complaints', path: '/complaints', permission: 'complaints.answer', phase: 7 },
  { key: 'messages', path: '/messages', permission: 'messages.send', phase: 7 },
] as const;

/** Pages that belong to a section under another address. */
export const sectionOf: Record<string, string> = {
  zones: 'drivers',
  rounds: 'drivers',
  handovers: 'finance',
  payouts: 'finance',
  payments: 'finance',
};

/** The last phase that is finished. A section of a later one stays out of the sidebar: an empty page helps nobody. */
export const builtPhase = 5;

export type Section = (typeof sections)[number];
