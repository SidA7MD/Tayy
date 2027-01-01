import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { fireEvent, render, screen, waitFor, within } from '@testing-library/react';
import { HttpResponse, http as mock } from 'msw';
import { setupServer } from 'msw/node';
import { createMemoryRouter, RouterProvider } from 'react-router';
import i18n from '@/i18n';
import { routes } from '@/routes';
import { moved } from './order';

const zone = { id: 'z1', code: 'teyarett', name: { ar: 'تيارت', fr: 'Teyarett' }, isOpen: true };
const sidi = {
  id: 'd1',
  fullName: 'Sidi Brahim',
  phone: '+22236000011',
  vehicle: 'Moto',
  plate: '1234 AA 00',
  zones: [zone],
  onDuty: true,
  cashOnHand: 12340,
  cashLimit: 10000,
  status: 'active',
};
const stop = (id: string, type: string, title: string, orderCode: string, status = 'pending') => ({
  id,
  type,
  status,
  position: 1,
  title,
  zone: type.startsWith('laundry') ? null : zone.name,
  from: type === 'pickup' ? '2027-01-04T16:00:00Z' : null,
  to: type === 'pickup' ? '2027-01-04T18:00:00Z' : null,
  orderCode,
  bags: 2,
});
const round = {
  day: '2027-01-04',
  remaining: 2,
  done: 1,
  cashOnHand: 2340,
  version: 7,
  stops: [
    stop('s1', 'delivery', 'Cheikh', 'TY-2468', 'done'),
    stop('s2', 'pickup', 'Mariem Ahmed', 'TY-2481'),
    stop('s3', 'laundry_dropoff', 'En-Nour', 'TY-2481'),
  ],
};
let writes: Record<string, unknown>[] = [];

const api = setupServer(
  mock.get('*/v1/auth/admin/session', () =>
    HttpResponse.json({
      userId: 'u1',
      fullName: 'Aïcha',
      role: 'owner',
      permissions: ['orders.read', 'partners.manage', 'orders.dispatch'],
      csrfToken: 'csrf',
    }),
  ),
  mock.get('*/v1/admin/drivers', () => HttpResponse.json([sidi])),
  mock.get('*/v1/admin/zones', () => HttpResponse.json([zone])),
  mock.get('*/v1/admin/rounds/d1/2027-01-04', () => HttpResponse.json(round)),
);
beforeAll(() => api.listen());
afterAll(() => api.close());
beforeEach(async () => {
  writes = [];
  await i18n.changeLanguage('fr');
});
afterEach(() => api.resetHandlers());

const open = (path: string) =>
  render(
    <QueryClientProvider client={new QueryClient({ defaultOptions: { queries: { retry: false } } })}>
      <RouterProvider router={createMemoryRouter(routes, { initialEntries: [path] })} />
    </QueryClientProvider>,
  );
const type = (label: string, value: string) =>
  fireEvent.change(screen.getByLabelText(label), { target: { value } });
const click = (name: string) => fireEvent.click(screen.getByRole('button', { name }));

test('the list shows who works and who holds too much cash', async () => {
  open('/drivers');
  const row = (await screen.findByText('Sidi Brahim')).closest('tr') as HTMLElement;
  expect(within(row).getByText('En service')).toBeTruthy();
  expect(within(row).getByText(/^Limite/).textContent).toContain('10\u00a0000');
  expect(within(row).getByRole('link', { name: 'Voir la tournée' }).getAttribute('href')).toMatch(
    /^\/rounds\/d1\/\d{4}-\d\d-\d\d$/,
  );
  expect(screen.getByRole('link', { name: 'Livreurs et zones' }).getAttribute('aria-current')).toBe('page');
});

test('a new driver gives a PIN to hand over, shown once', async () => {
  api.use(
    mock.post('*/v1/admin/drivers', async ({ request }) => {
      writes.push((await request.json()) as Record<string, unknown>);
      return writes.length === 1
        ? HttpResponse.json({ code: 'validation_failed', errors: { phone: ['taken'] } }, { status: 400 })
        : HttpResponse.json({ userId: 'd2', temporaryPin: '482913' }, { status: 201 });
    }),
  );
  open('/drivers');
  await screen.findByText('Sidi Brahim');
  click('Nouveau livreur');
  const dialog = await screen.findByRole('dialog');
  type('Nom', 'Moussa Ba');
  type('Téléphone', '36 00 00 12');
  type('Véhicule', 'Moto');
  fireEvent.click(await within(dialog).findByLabelText('Teyarett'));
  click('Créer et voir le code PIN');
  expect(await screen.findByText('Déjà utilisé')).toBeTruthy();
  click('Créer et voir le code PIN');

  expect(await screen.findByText('482913')).toBeTruthy();
  expect(screen.getByText(/36\s00\s00\s12/)).toBeTruthy();
  expect(writes[1]).toEqual({
    fullName: 'Moussa Ba',
    phone: '+22236000012',
    vehicle: 'Moto',
    plate: null,
    zoneIds: ['z1'],
    cashLimit: 10000,
    status: 'active',
  });
  click('Je l’ai donné');
  expect(screen.queryByText('482913')).toBeNull();
});

test('a reset says what it does before it does it', async () => {
  api.use(
    mock.post('*/v1/admin/users/d1/reset-pin', () =>
      HttpResponse.json({ userId: 'd1', temporaryPin: '730518' }),
    ),
  );
  open('/drivers');
  fireEvent.click(await screen.findByRole('button', { name: 'Sidi Brahim' }));
  await screen.findByLabelText('Teyarett');
  click('Nouveau code PIN');
  expect(screen.getByText(/L’ancien code ne marchera plus/)).toBeTruthy();
  click('Nouveau code PIN');
  expect(await screen.findByText('730518')).toBeTruthy();
});

test('dragging a stop saves the order, and a refusal puts it back', async () => {
  api.use(
    mock.put('*/v1/admin/rounds/d1/2027-01-04', async ({ request }) => {
      writes.push((await request.json()) as Record<string, unknown>);
      return HttpResponse.json(
        { code: 'validation_failed', errors: { stopIds: ['wrong_sequence'] } },
        { status: 400 },
      );
    }),
  );
  open('/rounds/d1/2027-01-04');
  const laundry = (await screen.findByText('En-Nour')).closest('li') as HTMLElement;
  const customer = screen.getByText('Mariem Ahmed').closest('li') as HTMLElement;
  expect(within(customer).getByText(/2 sacs/)).toBeTruthy();
  fireEvent.dragStart(laundry);
  fireEvent.drop(customer);

  expect(await screen.findByText(/se collecte avant d’être déposée/)).toBeTruthy();
  expect(writes[0]).toEqual({ stopIds: ['s1', 's3', 's2'], version: 7 });
  const titles = screen.getAllByRole('listitem').map((li) => li.textContent);
  expect(titles.findIndex((t) => t?.includes('Mariem'))).toBeLessThan(
    titles.findIndex((t) => t?.includes('En-Nour')),
  );
});

test('the arrows do the same without a mouse, and a finished stop stays', async () => {
  api.use(
    mock.put('*/v1/admin/rounds/d1/2027-01-04', async ({ request }) => {
      const body = (await request.json()) as { stopIds: string[] };
      writes.push(body);
      return HttpResponse.json({
        ...round,
        version: 8,
        stops: body.stopIds.map((id) => round.stops.find((s) => s.id === id)),
      });
    }),
  );
  open('/rounds/d1/2027-01-04');
  await screen.findByText('Mariem Ahmed');
  expect(screen.queryByRole('button', { name: 'Descendre : Cheikh' })).toBeNull();
  click('Monter : Mariem Ahmed');
  await waitFor(() => expect(writes[0]?.stopIds).toEqual(['s2', 's1', 's3']));
});

test('a row takes the place it is dropped on', () => {
  const rows = ['a', 'b', 'c'].map((id) => ({ id }));
  expect(moved(rows, 'a', 'c').map((r) => r.id)).toEqual(['b', 'c', 'a']);
  expect(moved(rows, 'c', 'a').map((r) => r.id)).toEqual(['c', 'a', 'b']);
  expect(moved(rows, 'x', 'a')).toBe(rows);
});
