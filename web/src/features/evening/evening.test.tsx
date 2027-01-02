import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { fireEvent, render, screen, waitFor } from '@testing-library/react';
import { HttpResponse, http as mock } from 'msw';
import { setupServer } from 'msw/node';
import { createMemoryRouter, RouterProvider } from 'react-router';
import i18n from '@/i18n';
import { routes } from '@/routes';

const soon = (minutes: number) => new Date(Date.now() + minutes * 60_000).toISOString();
const evening = {
  day: '2027-01-04',
  planned: true,
  booking: { state: 'closed', closesAt: null, opensAt: '2027-01-05T08:00:00Z' },
  closedByHand: false,
  booked: 6,
  places: 8,
  toSend: 2,
  toCollect: { total: 6, done: 1 },
  toDeliver: { total: 4, done: 0 },
  readyBy: soon(60),
  warnAt: soon(-60),
  laundries: [
    {
      id: 'l1',
      name: 'En-Nour',
      phone: '+22245000401',
      toLeave: 4,
      bagsToLeave: 7,
      ready: 3,
      due: 4,
      notReady: ['TY-2481'],
    },
  ],
  drivers: [
    {
      id: 'd1',
      name: 'Sidi Brahim',
      onDuty: true,
      left: 9,
      lastVisit: '2027-01-04T23:55:00Z',
      tooLong: true,
    },
  ],
};
let shown: object = evening;
let writes: unknown[] = [];

const api = setupServer(
  mock.get('*/v1/auth/admin/session', () =>
    HttpResponse.json({
      userId: 'u1',
      fullName: 'Aïcha',
      role: 'owner',
      permissions: ['orders.read', 'orders.dispatch', 'partners.manage', 'settings.manage'],
      csrfToken: 'csrf',
    }),
  ),
  mock.get('*/v1/admin/orders', () => HttpResponse.json({ items: [], nextCursor: null })),
  mock.get('*/v1/admin/laundries', () => HttpResponse.json([])),
  mock.get('*/v1/admin/drivers', () => HttpResponse.json([])),
  mock.get('*/v1/admin/evening', () => HttpResponse.json(shown)),
  mock.post('*/v1/admin/evening/send', async ({ request }) => {
    const body = (await request.json()) as { acceptOverCapacity: boolean };
    writes.push(body);
    return HttpResponse.json(
      body.acceptOverCapacity
        ? { sent: 1, notSent: [] }
        : { sent: 1, notSent: [{ orderCode: 'TY-2490', reason: 'laundry_over_capacity' }] },
    );
  }),
  mock.put('*/v1/admin/evening/booking', async ({ request }) => {
    writes.push(await request.json());
    shown = { ...evening, closedByHand: true };
    return HttpResponse.json(shown);
  }),
);

beforeAll(() => api.listen());
beforeEach(async () => {
  shown = evening;
  writes = [];
  await i18n.changeLanguage('fr');
});
afterAll(() => api.close());

function open() {
  const router = createMemoryRouter(routes, { initialEntries: ['/evening'] });
  render(
    <QueryClientProvider client={new QueryClient({ defaultOptions: { queries: { retry: false } } })}>
      <RouterProvider router={router} />
    </QueryClientProvider>,
  );
}

test('tonight: what is not ready is named in time to call, and a trip that is too long too', async () => {
  open();
  expect(await screen.findByText('3 sur 4 prêtes')).toBeTruthy();
  expect(screen.getByRole('link', { name: 'TY-2481' }).getAttribute('href')).toBe('/orders?order=TY-2481');
  expect(screen.getByText(/À laisser : 4 commandes, 7 sacs/)).toBeTruthy();
  expect(screen.getByText(/La dernière visite serait après la fin/)).toBeTruthy();
  expect(screen.getByText(/n’est pas prête à la laverie/)).toBeTruthy(); // the same on every page
});

test('every order is sent in one click, and a full laundry asks first', async () => {
  open();
  fireEvent.click(await screen.findByRole('button', { name: 'Envoyer les 2 commandes' }));
  expect(await screen.findByText(/trop de pièces pour la laverie/)).toBeTruthy();
  fireEvent.click(screen.getByRole('button', { name: 'Envoyer quand même' }));

  await waitFor(() => expect(writes.length).toBe(2));
  expect(writes).toEqual([
    { laundryId: null, driverId: null, acceptOverCapacity: false },
    { laundryId: null, driverId: null, acceptOverCapacity: true },
  ]);
});

test('until the plan is saved, every page says that the old hours still count', async () => {
  shown = { ...evening, planned: false, readyBy: null, warnAt: null };
  open();
  const alert = await screen.findByText(/nouvelles heures ne sont pas actives/);
  expect(alert.getAttribute('href')).toBe('/app-control/plan');
});

test('booking closes for one evening, and opens again', async () => {
  shown = { ...evening, booking: { state: 'open', closesAt: soon(120), opensAt: null } };
  open();
  fireEvent.click(await screen.findByRole('button', { name: 'Fermer pour ce soir' }));
  expect(await screen.findByRole('button', { name: 'Rouvrir' })).toBeTruthy();
  expect(writes).toEqual([{ open: false }]);
});
