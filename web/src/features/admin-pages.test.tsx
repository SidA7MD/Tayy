import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { fireEvent, render, screen, waitFor, within } from '@testing-library/react';
import { HttpResponse, http as mock } from 'msw';
import { setupServer } from 'msw/node';
import { createMemoryRouter, RouterProvider } from 'react-router';
import i18n from '@/i18n';
import { routes } from '@/routes';
import { exampleOrder } from './prices/example';

/** Task 2.12: laundries, prices, the day of work, districts and settings, changed on screen. */
const owner = ['orders.read', 'partners.manage', 'prices.manage', 'settings.manage'];
let permissions = owner;
let writes: { method: string; path: string; match: string | null; body: Record<string, unknown> }[] = [];

const laundry = {
  id: 'l1',
  name: { ar: 'النور', fr: 'En-Nour' },
  phone: '+22245000401',
  addressLine: 'Avenue principale',
  location: { lat: 18.128, lng: -15.952 },
  dailyCapacity: 150,
  load: 130,
  acceptingJobs: true,
  contractSignedOn: '2026-12-15',
  payoutPhone: '+22245000401',
  status: 'active',
  owed: 22560,
};
const khadija = { id: 'p1', fullName: 'Khadija', phone: '+22246000001', mustChangePin: false };
let late: { id: string }[] = [];
const garment = (code: string, fr: string, ar: string, customerPrice: number, laundryPrice: number) => ({
  id: `c-${code}`,
  code,
  name: { ar, fr },
  icon: code,
  isActive: true,
  customerPrice,
  laundryPrice,
});
const garments = [
  garment('boubou', 'Boubou', 'دراعة', 52, 50),
  garment('melhfa', 'Melhfa', 'ملحفة', 22, 20),
  garment('other', 'Autres vêtements', 'ملابس أخرى', 32, 30),
];
const rows = garments.map(({ id, customerPrice, laundryPrice }) => ({
  categoryId: id,
  customerPrice,
  laundryPrice,
}));
const settings = {
  maintenance: false,
  maintenanceMessage: null,
  bookingOpen: true,
  bookingDays: 4,
  minVersion: { customer: { android: '0.1.0' } },
  deliveryFee: 0,
  freeDeliveryFrom: null,
  minimumOrder: 0,
  averagePiecesPerBag: 10,
  claimWindowHours: 48,
  supportWhatsApp: '+22245000000',
  supportHours: '08:00-22:00',
  bankilyEnabled: false,
};
let settingsVersion = '"v1-gzip"';

const keep = async (request: Request) => {
  writes.push({
    method: request.method,
    path: new URL(request.url).pathname.replace('/v1/admin', ''),
    match: request.headers.get('If-Match'),
    body: (await request.json()) as Record<string, unknown>,
  });
};
const refuse = (status: number, code: string, errors?: Record<string, string[]>) =>
  HttpResponse.json({ code, errors }, { status });
const saves = (method: 'post' | 'put' | 'patch', path: string, reply: (body: never) => Response) =>
  api.use(
    mock[method](`*/v1/admin${path}`, async ({ request }) => {
      await keep(request);
      return reply(writes.at(-1)?.body as never);
    }),
  );

const api = setupServer(
  mock.get('*/v1/auth/admin/session', () =>
    HttpResponse.json({ userId: 'u1', fullName: 'Aïcha', role: 'owner', permissions, csrfToken: 'csrf' }),
  ),
  mock.get('*/v1/admin/laundries', () =>
    HttpResponse.json([laundry, { ...laundry, id: 'l2', status: 'paused' }]),
  ),
  mock.get('*/v1/admin/laundries/l1', () => HttpResponse.json(laundry)),
  mock.get('*/v1/admin/laundries/l1/users', () => HttpResponse.json([khadija])),
  mock.get('*/v1/admin/orders', () => HttpResponse.json({ items: late, nextCursor: null })),
  mock.get('*/v1/admin/zones', () =>
    HttpResponse.json([{ id: 'z1', code: 'ksar', name: { ar: 'لكصر', fr: 'Ksar' }, isOpen: false }]),
  ),
  mock.get('*/v1/admin/categories', () => HttpResponse.json(garments)),
  mock.get('*/v1/admin/prices', () =>
    HttpResponse.json([
      { id: 'p2', effectiveFrom: '2099-01-01T00:00:00Z', note: 'Hausse', prices: rows },
      { id: 'p1', effectiveFrom: '2026-12-01T00:00:00Z', note: null, prices: rows },
    ]),
  ),
  mock.get('*/v1/admin/settings', () => HttpResponse.json(settings, { headers: { ETag: settingsVersion } })),
);

beforeAll(() => api.listen());
afterEach(async () => {
  api.resetHandlers();
  permissions = owner;
  writes = [];
  settingsVersion = '"v1-gzip"';
  await i18n.changeLanguage('fr');
});
afterAll(() => api.close());

function open(path: string) {
  const router = createMemoryRouter(routes, { initialEntries: [path] });
  render(
    <QueryClientProvider client={new QueryClient({ defaultOptions: { queries: { retry: false } } })}>
      <RouterProvider router={router} />
    </QueryClientProvider>,
  );
  return router;
}
const click = (name: string | RegExp) => fireEvent.click(screen.getByRole('button', { name }));
const type = (label: string, value: string) =>
  fireEvent.change(screen.getByLabelText(label), { target: { value } });

test('laundries show their capacity, what is owed, and why one gets nothing', async () => {
  open('/laundries');
  const table = within(await screen.findByRole('table'));
  expect(table.getAllByText('22 560 MRU')).toHaveLength(2);
  expect(table.getByText('Reçoit des commandes')).toBeTruthy();
  expect(table.getByText('En pause')).toBeTruthy();
});

test('a person of the laundry gets a PIN, and a forgotten one is replaced', async () => {
  saves('post', '/laundries/l1/users', () =>
    HttpResponse.json({ userId: 'p2', temporaryPin: '482913' }, { status: 201 }),
  );
  api.use(
    mock.post('*/v1/admin/users/p1/reset-pin', () =>
      HttpResponse.json({ userId: 'p1', temporaryPin: '730518' }),
    ),
  );
  open('/laundries/l1');
  expect(await screen.findByText('Khadija')).toBeTruthy();

  fireEvent.click(screen.getByRole('button', { name: 'Nouvelle connexion' }));
  const dialog = within(await screen.findByRole('dialog'));
  fireEvent.change(dialog.getByLabelText('Nom'), { target: { value: 'Oumar' } });
  fireEvent.change(dialog.getByLabelText('Téléphone'), { target: { value: '46 00 00 02' } });
  fireEvent.click(dialog.getByRole('button', { name: 'Créer et voir le code PIN' }));
  expect(await screen.findByText('482913')).toBeTruthy();
  expect(writes[0]?.body).toEqual({ fullName: 'Oumar', phone: '+22246000002' });
  fireEvent.click(screen.getByRole('button', { name: 'Je l’ai donné' }));

  fireEvent.click(screen.getByRole('button', { name: 'Nouveau code PIN' }));
  expect(screen.getByText(/L’ancien code ne marchera plus/)).toBeTruthy();
  fireEvent.click(screen.getByRole('button', { name: 'Donner un nouveau code PIN' }));
  expect(await screen.findByText('730518')).toBeTruthy();
});

test('without a contract there is no sign-in yet', async () => {
  api.use(
    mock.get('*/v1/admin/laundries/l1', () => HttpResponse.json({ ...laundry, contractSignedOn: null })),
    mock.get('*/v1/admin/laundries/l1/users', () => HttpResponse.json([])),
  );
  open('/laundries/l1');
  expect(await screen.findByText(/Écrivez d’abord la date du contrat/)).toBeTruthy();
  expect(screen.queryByRole('button', { name: 'Nouvelle connexion' })).toBeNull();
});

test('late orders are told on every page', async () => {
  late = [{ id: 'o1' }, { id: 'o2' }];
  open('/laundries');
  const alert = await screen.findByText('2 commandes en retard ou sans livreur : voir');
  expect(alert.getAttribute('href')).toBe('/orders?status=late');
  late = [];
});

test('a laundry is changed as a whole, and the list opens again', async () => {
  saves('patch', '/laundries/l1', () => HttpResponse.json({ ...laundry, dailyCapacity: 200 }));
  const router = open('/laundries/l1');
  await screen.findByDisplayValue('En-Nour');
  type('Pièces par jour', '200');
  type('Numéro Bankily pour ses versements', '');
  click('Enregistrer');

  await waitFor(() => expect(router.state.location.pathname).toBe('/laundries'));
  expect(writes[0]?.body).toEqual({
    name: { fr: 'En-Nour', ar: 'النور' },
    phone: '+22245000401',
    addressLine: 'Avenue principale',
    location: { lat: 18.128, lng: -15.952 },
    dailyCapacity: 200,
    contractSignedOn: '2026-12-15',
    payoutPhone: null,
    status: 'active',
  });
});

test('a new laundry names what is missing', async () => {
  open('/laundries/new');
  await screen.findByLabelText('Nom en français');
  click('Enregistrer');
  await waitFor(() => expect(screen.getAllByText('Vérifiez ce champ').length).toBeGreaterThan(3));
  expect(writes).toHaveLength(0);
});

test('a district opens with an outline pasted from geojson.io', async () => {
  let outlined = false;
  saves('patch', '/zones/z1', (body: { area?: unknown }) => {
    outlined = !!body.area;
    return outlined
      ? HttpResponse.json({})
      : refuse(400, 'validation_failed', { area: ['required_to_open'] });
  });
  open('/zones');
  fireEvent.click(await screen.findByRole('button', { name: 'Ksar' }));
  fireEvent.click(screen.getByLabelText('Ouvert aux clients'));
  click('Enregistrer');
  expect(await screen.findByText('Il faut un contour pour ouvrir ce quartier')).toBeTruthy();

  const ring = [
    [-15.98, 18.1],
    [-15.93, 18.1],
    [-15.93, 18.15],
    [-15.98, 18.1],
  ];
  type('Contour (GeoJSON)', JSON.stringify({ type: 'Polygon', coordinates: [ring] }));
  click('Enregistrer');
  await waitFor(() => expect(screen.queryByRole('dialog')).toBeNull());
  expect(writes.at(-1)?.body).toMatchObject({
    code: 'ksar',
    isOpen: true,
    area: { type: 'MultiPolygon', coordinates: [[ring]] },
  });
});

test('the example order gives 638, 600 and 38', () => {
  expect(exampleOrder(rows, garments)).toEqual({ customer: 638, laundry: 600, margin: 38 });
  expect(exampleOrder(rows.slice(1), garments)).toBeUndefined();
});

test('new prices are compared with the old ones before they are published', async () => {
  saves('post', '/prices', () => HttpResponse.json({}, { status: 201 }));
  open('/prices');
  await screen.findByText('En vigueur');
  expect(screen.getByText('À venir')).toBeTruthy();
  click('Modifier les prix');
  const dialog = within(await screen.findByRole('dialog'));
  const boubou = within(dialog.getByRole('group', { name: 'Boubou' }));
  fireEvent.change(boubou.getByLabelText('Client paie'), { target: { value: '5x' } });
  click('Comparer avant de publier');
  expect(await screen.findByText('Un nombre entier')).toBeTruthy();

  fireEvent.change(boubou.getByLabelText('Client paie'), { target: { value: '62' } });
  type('À partir du', '2099-02-01');
  click('Comparer avant de publier');
  expect(await screen.findByText('678 MRU')).toBeTruthy(); // 638 and 4 times 10 more
  expect(screen.getByText(/votre marge 78 MRU/)).toBeTruthy();
  click('Publier ces prix');

  await waitFor(() => expect(screen.queryByRole('dialog')).toBeNull());
  expect(writes[0]?.body).toEqual({
    effectiveFrom: '2099-02-01T00:00:00Z',
    note: null,
    prices: [{ categoryId: 'c-boubou', customerPrice: 62, laundryPrice: 50 }, ...rows.slice(1)],
  });
});

test('a garment waiting to be counted cannot be taken off', async () => {
  saves('patch', '/categories/c-melhfa', () => refuse(409, 'category_in_use'));
  open('/prices');
  fireEvent.click(await screen.findByRole('button', { name: 'Melhfa' }));
  fireEvent.click(screen.getByLabelText('Proposé aux clients'));
  click('Enregistrer');
  expect(await screen.findByText(/commandes non comptées/)).toBeTruthy();
  expect(writes[0]?.body).toMatchObject({ code: 'melhfa', isActive: false });
});

test('settings go back whole, with the version they were read with', async () => {
  saves('put', '/settings', (body: object) => HttpResponse.json(body, { headers: { ETag: '"v2"' } }));
  open('/app-control/settings');
  await screen.findByLabelText('Les clients peuvent commander');
  type('Frais de livraison (MRU)', '50');
  type('Livraison gratuite à partir de (MRU)', '500');
  type('Clients · iPhone', '1.2.0');
  click('Enregistrer');

  expect(await screen.findByText('Réglages enregistrés.')).toBeTruthy();
  expect(writes[0]?.match).toBe('"v1"'); // the proxy's mark is not part of it
  expect(writes[0]?.body).toEqual({
    ...settings,
    deliveryFee: 50,
    freeDeliveryFrom: 500,
    minVersion: { customer: { android: '0.1.0', ios: '1.2.0' } },
  });

  type('Commande minimum (MRU)', '100');
  click('Enregistrer');
  await waitFor(() => expect(writes[1]?.match).toBe('"v2"'));
});

test('two owners at once: the second reads again before saving', async () => {
  saves('put', '/settings', () => refuse(412, 'version_conflict'));
  open('/app-control/settings');
  await screen.findByLabelText('Les clients peuvent commander');
  type('Message en français', 'Pause');
  click('Enregistrer');
  expect(await screen.findByText('Vérifiez ce champ')).toBeTruthy(); // half of the customers would read nothing
  type('Message en arabe', 'توقف');
  click('Enregistrer');

  expect(await screen.findByText(/vient de changer les réglages/)).toBeTruthy();
  settingsVersion = '"v9"';
  click('Relire les réglages');
  await waitFor(() =>
    expect((screen.getByLabelText('Message en français') as HTMLInputElement).value).toBe(''),
  );
});

const plan = {
  active: false,
  bookFrom: '08:00',
  bookUntil: '18:00',
  collectFrom: '18:00',
  collectUntil: '20:00',
  readyBy: '19:30',
  warnAt: '16:00',
  deliverFrom: '20:00',
  deliverUntil: '23:59',
  places: 8,
  minutesPerVisit: 12,
  weekdays: [0, 1, 2, 3, 4, 5, 6],
  laundryId: null,
  driverId: null,
  autoSend: true,
};

test('the day of work is saved whole, and says when it asks too much of the driver', async () => {
  api.use(
    mock.get('*/v1/admin/evening-plan', () => HttpResponse.json(plan)),
    mock.get('*/v1/admin/drivers', () => HttpResponse.json([])),
  );
  saves('put', '/evening-plan', (body: object) => HttpResponse.json({ ...body, active: true }));
  open('/app-control/plan');
  expect(await screen.findByText('Le livreur a le temps pour 10 collectes.')).toBeTruthy();

  type('Commandes par soir, au plus', '14');
  expect(await screen.findByText(/plus que ce qu’il peut collecter \(10\)/)).toBeTruthy();
  type('Commandes par soir, au plus', '10');
  type('Tout doit être prêt à', '21:00'); // after the deliveries have begun
  click('Enregistrer');
  expect(await screen.findByText('Vérifiez ce champ')).toBeTruthy();
  type('Tout doit être prêt à', '19:00');
  await screen.findByRole('option', { name: 'En-Nour' }).catch(() => undefined);
  type('Laverie principale', 'l1');
  fireEvent.click(screen.getByLabelText('vendredi'));
  click('Enregistrer');

  expect(await screen.findByText(/La journée est enregistrée/)).toBeTruthy();
  const { active: _, ...sent } = plan;
  const body = writes[0]?.body as typeof plan;
  expect({ ...body, weekdays: [...body.weekdays].sort() }).toEqual({
    ...sent,
    places: 10,
    readyBy: '19:00',
    laundryId: 'l1',
    weekdays: [0, 1, 2, 3, 4, 6],
  });
});

test('closing days lists the customers to call', async () => {
  saves('post', '/slot-closures', () =>
    HttpResponse.json([{ id: 'o1', code: 'TY-2481', customer: 'Mariem Ahmed' }], { status: 201 }),
  );
  open('/app-control/holidays');
  await screen.findByLabelText('Premier jour');
  type('Premier jour', '2027-03-20');
  type('Dernier jour', '2027-03-21');
  type('Raison', 'Aïd');
  click('Fermer ces jours');

  expect(await screen.findByText('Jours fermés. 1 client à appeler :')).toBeTruthy();
  expect(screen.getByRole('link', { name: 'TY-2481' }).getAttribute('href')).toBe('/orders?order=TY-2481');
  expect(writes[0]?.body).toEqual({
    from: '2027-03-20T00:00:00Z',
    to: '2027-03-22T00:00:00.000Z',
    reason: 'Aïd',
  });
});

test('a role without the permission reads the refusal, in Arabic too', async () => {
  permissions = ['orders.read'];
  await i18n.changeLanguage('ar');
  open('/app-control/plan');
  expect(await screen.findByText('دورك لا يسمح بهذا.')).toBeTruthy();
});
