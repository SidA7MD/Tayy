import { Navigate, type RouteObject } from 'react-router';
import { sections } from '@/features/shell/sections';
import { RequireSession, SectionPage } from '@/features/shell/shell';
import { CodePage, SignInPage } from '@/features/sign-in/sign-in-pages';

export const routes: RouteObject[] = [
  { path: '/sign-in', element: <SignInPage /> },
  { path: '/sign-in/code', element: <CodePage /> },
  {
    element: <RequireSession />,
    children: [
      // Before phase 6 the address of the admin opens Commandes.
      { index: true, element: <Navigate to="/orders" replace /> },
      ...sections.map((section) => ({ path: section.path, element: <SectionPage section={section} /> })),
      { path: '*', element: <Navigate to="/orders" replace /> },
    ],
  },
];
