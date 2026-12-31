import { lazy } from 'react';
import { Navigate, type RouteObject } from 'react-router';
import { sections } from '@/features/shell/sections';
import { RequireSession, SectionPage } from '@/features/shell/shell';
import { CodePage, SignInPage } from '@/features/sign-in/sign-in-pages';

// A section loads when it is opened.
const NewOrderPage = lazy(() => import('@/features/orders/new-order-page'));
const OrdersPage = lazy(() => import('@/features/orders/orders-page'));

export const routes: RouteObject[] = [
  { path: '/sign-in', element: <SignInPage /> },
  { path: '/sign-in/code', element: <CodePage /> },
  {
    element: <RequireSession />,
    children: [
      // Before phase 6 the address of the admin opens Commandes.
      { index: true, element: <Navigate to="/orders" replace /> },
      { path: '/orders', element: <OrdersPage /> },
      { path: '/orders/new', element: <NewOrderPage /> },
      ...sections
        .filter((section) => section.key !== 'orders')
        .map((section) => ({ path: section.path, element: <SectionPage section={section} /> })),
      { path: '*', element: <Navigate to="/orders" replace /> },
    ],
  },
];
