import { type ComponentType, lazy } from 'react';
import { Navigate, type RouteObject } from 'react-router';
import { Allowed } from '@/features/shell/allowed';
import { sections } from '@/features/shell/sections';
import { RequireSession, SectionPage } from '@/features/shell/shell';
import { CodePage, SignInPage } from '@/features/sign-in/sign-in-pages';

// A section loads when it is opened.
const NewOrderPage = lazy(() => import('@/features/orders/new-order-page'));
const OrdersPage = lazy(() => import('@/features/orders/orders-page'));
const LaundriesPage = lazy(() => import('@/features/laundries/laundries-page'));
const LaundryPage = lazy(() => import('@/features/laundries/laundry-page'));
const PricesPage = lazy(() => import('@/features/prices/prices-page'));
const SettingsPage = lazy(() => import('@/features/app-control/settings-page'));
const PlanPage = lazy(() => import('@/features/app-control/plan-page'));
const EveningPage = lazy(() => import('@/features/evening/evening-page'));
const HolidaysPage = lazy(() => import('@/features/app-control/holidays-page'));
const DriversPage = lazy(() => import('@/features/drivers/drivers-page'));
const RoundPage = lazy(() => import('@/features/drivers/round-page'));
const FinancePage = lazy(() => import('@/features/finance/finance-page'));
const HandoversPage = lazy(() => import('@/features/finance/handovers-page'));
const PayoutsPage = lazy(() => import('@/features/finance/payouts-page'));
const PaymentsPage = lazy(() => import('@/features/finance/payments-page'));
const ZonesPage = lazy(() => import('@/features/zones/zones-page'));

/** A page behind the permission of its section. */
const page = (path: string, permission: string, Page: ComponentType): RouteObject => ({
  path,
  element: (
    <Allowed to={permission}>
      <Page />
    </Allowed>
  ),
});

const built: RouteObject[] = [
  page('/orders', 'orders.read', OrdersPage),
  page('/orders/new', 'orders.create', NewOrderPage),
  page('/laundries', 'partners.manage', LaundriesPage),
  page('/laundries/new', 'partners.manage', LaundryPage),
  page('/laundries/:laundryId', 'partners.manage', LaundryPage),
  page('/prices', 'prices.manage', PricesPage),
  page('/app-control/settings', 'settings.manage', SettingsPage),
  page('/app-control/plan', 'settings.manage', PlanPage),
  page('/evening', 'orders.dispatch', EveningPage),
  page('/app-control/holidays', 'prices.manage', HolidaysPage),
  page('/drivers', 'partners.manage', DriversPage),
  page('/rounds/:driverId/:day', 'orders.dispatch', RoundPage),
  page('/zones', 'partners.manage', ZonesPage),
  page('/finance', 'finance.confirm', FinancePage),
  page('/handovers', 'finance.confirm', HandoversPage),
  page('/payouts', 'finance.confirm', PayoutsPage),
  page('/payments', 'finance.confirm', PaymentsPage),
];

export const routes: RouteObject[] = [
  { path: '/sign-in', element: <SignInPage /> },
  { path: '/sign-in/code', element: <CodePage /> },
  {
    element: <RequireSession />,
    children: [
      // Before phase 6 the address of the admin opens Commandes.
      { index: true, element: <Navigate to="/orders" replace /> },
      ...built,
      // The sections of the later phases say when they arrive.
      ...sections
        .filter((section) => !built.some((route) => route.path === section.path))
        .map((section) => ({ path: section.path, element: <SectionPage section={section} /> })),
      { path: '*', element: <Navigate to="/orders" replace /> },
    ],
  },
];
