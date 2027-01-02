import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { fireEvent, render, screen, waitFor } from '@testing-library/react';
import { HttpResponse, http as mock } from 'msw';
import { setupServer } from 'msw/node';
import { createMemoryRouter, RouterProvider } from 'react-router';
import i18n from './i18n';
import { routes } from './routes';

const owner = {
  userId: '01970000-0000-7000-8000-000000000001',
  fullName: 'Propriétaire Thiyabi',
  role: 'owner',
  permissions: [
    'orders.read',
    'customers.read',
    'partners.manage',
    'prices.manage',
    'settings.manage',
    'finance.confirm',
  ],
  csrfToken: 'csrf-owner',
};
const support = {
  ...owner,
  fullName: 'Aïcha',
  role: 'support',
  permissions: ['orders.read', 'messages.send'],
};

let session: typeof owner | null = null;
const signedOut: string[] = [];
const api = setupServer(
  mock.get('*/v1/admin/orders', () => HttpResponse.json({ items: [], nextCursor: null })),
  mock.get('*/v1/admin/laundries', () => HttpResponse.json([])),
  mock.get('*/v1/auth/admin/session', () =>
    session ? HttpResponse.json(session) : HttpResponse.json({ code: 'unauthenticated' }, { status: 401 }),
  ),
  mock.post('*/v1/auth/admin', async ({ request }) => {
    const { password } = (await request.json()) as { password: string };
    return password === 'correct horse battery'
      ? HttpResponse.json({ mfaToken: 'mfa-1' })
      : HttpResponse.json({ code: 'credentials_invalid', traceId: 'abc' }, { status: 401 });
  }),
  mock.post('*/v1/auth/admin/mfa', async ({ request }) => {
    const { code } = (await request.json()) as { code: string };
    if (code !== '402981') return HttpResponse.json({ code: 'mfa_invalid' }, { status: 401 });
    session = owner;
    return HttpResponse.json(owner);
  }),
  mock.delete('*/v1/auth/admin/session', ({ request }) => {
    signedOut.push(request.headers.get('X-CSRF-Token') ?? '');
    session = null;
    return new HttpResponse(null, { status: 204 });
  }),
);

beforeAll(() => api.listen());
afterEach(async () => {
  api.resetHandlers();
  session = null;
  signedOut.length = 0;
  await i18n.changeLanguage('fr');
});
afterAll(() => api.close());

function open(path: string) {
  const router = createMemoryRouter(routes, { initialEntries: [path] });
  const queries = new QueryClient({ defaultOptions: { queries: { retry: false } } });
  render(
    <QueryClientProvider client={queries}>
      <RouterProvider router={router} />
    </QueryClientProvider>,
  );
  return router;
}

const type = (label: string, value: string) =>
  fireEvent.change(screen.getByLabelText(label), { target: { value } });

test('signing in takes the password, then the code, then opens the page that was asked for', async () => {
  const router = open('/prices');

  expect(await screen.findByRole('heading', { name: 'Connexion' })).toBeTruthy();
  type('Adresse e-mail', 'owner@thiyabi.mr');
  type('Mot de passe', 'correct horse battery');
  fireEvent.click(screen.getByRole('button', { name: 'Continuer' }));

  expect(await screen.findByRole('heading', { name: 'Code de vérification' })).toBeTruthy();
  type('Code à six chiffres', '402981');
  fireEvent.click(screen.getByRole('button', { name: 'Se connecter' }));

  expect(await screen.findByRole('heading', { name: 'Services et prix' })).toBeTruthy();
  expect(router.state.location.pathname).toBe('/prices');
  expect(screen.getByText(/Connecté : propriétaire/)).toBeTruthy();
});

test('a wrong password and a wrong code are explained in French', async () => {
  open('/sign-in');
  type('Adresse e-mail', 'owner@thiyabi.mr');
  type('Mot de passe', 'wrong');
  fireEvent.click(screen.getByRole('button', { name: 'Continuer' }));
  expect(await screen.findByText('Adresse e-mail ou mot de passe incorrect.')).toBeTruthy();

  type('Mot de passe', 'correct horse battery');
  fireEvent.click(screen.getByRole('button', { name: 'Continuer' }));
  type(await screen.findByLabelText('Code à six chiffres').then(() => 'Code à six chiffres'), '111111');
  fireEvent.click(screen.getByRole('button', { name: 'Se connecter' }));
  expect(await screen.findByText(/Code incorrect ou expiré/)).toBeTruthy();
});

test('the sidebar shows only what the role may use, and a forbidden address says so', async () => {
  session = support;
  open('/prices');

  expect(await screen.findByText('Votre rôle ne peut pas faire ceci.')).toBeTruthy();
  const sidebar = screen.getByRole('navigation');
  expect(sidebar.textContent).toContain('Commandes');
  expect(sidebar.textContent).not.toContain('Messages et équipe'); // not built yet
  expect(sidebar.textContent).not.toContain('Services et prix');
  expect(sidebar.textContent).not.toContain('Finances');
});

test('the address of the admin opens Commandes until the dashboard exists', async () => {
  session = owner;
  const router = open('/');

  expect(await screen.findByRole('heading', { name: 'Commandes' })).toBeTruthy();
  expect(router.state.location.pathname).toBe('/orders');
  expect(await screen.findByText('Aucune commande ici.')).toBeTruthy();
});

test('signing out sends the CSRF token and returns to sign-in', async () => {
  session = owner;
  const router = open('/orders');

  fireEvent.click(await screen.findByRole('button', { name: 'Se déconnecter' }));

  await waitFor(() => expect(router.state.location.pathname).toBe('/sign-in'));
  expect(signedOut).toEqual(['csrf-owner']);
});

test('Arabic mirrors the whole admin', async () => {
  session = owner;
  open('/orders');
  await screen.findByRole('heading', { name: 'Commandes' });

  fireEvent.click(screen.getByRole('button', { name: 'العربية' }));

  expect(await screen.findByRole('heading', { name: 'الطلبات' })).toBeTruthy();
  expect(document.documentElement.dir).toBe('rtl');
  expect(screen.getByText(/متصل: المالك/)).toBeTruthy();
});
