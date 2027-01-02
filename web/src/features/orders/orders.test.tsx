import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { fireEvent, render, screen, waitFor, within } from '@testing-library/react';
import { HttpResponse, http as mock } from 'msw';
import { setupServer } from 'msw/node';
import { createMemoryRouter, RouterProvider } from 'react-router';
import i18n from '@/i18n';
import { routes } from '@/routes';

const dispatcher = [
  'orders.read',
  'orders.create',
  'orders.dispatch',
  'orders.cancel',
  'orders.correct',
  'partners.manage',
];
let permissions = dispatcher;

const row = (code: string, more = {}) => ({
  id: `id-${code}`,
  code,
  customer: 'Mariem Ahmed',
  bags: 2,
  laundry: null,
  total: 638,
  totalIsFinal: false,
  status: 'placed',
  onHold: false,
  late: false,
  lateReason: null,
  pickupFrom: '2027-01-01T16:00:00Z',
  pickupTo: '2027-01-01T18:00:00Z',
  placedAt: '2026-12-31T10:00:00Z',
  ...more,
});

const order = (more = {}) => ({
  id: 'id-TY-2481',
  code: 'TY-2481',
  status: 'placed',
  onHold: false,
  source: 'app',
  customer: { name: 'Mariem Ahmed', phone: '+22245000000' },
  address: {
    id: 'a1',
    kind: 'home',
    label: 'Maison',
    zone: { id: 'z1', code: 'teyarett', name: { ar: 'تيارت', fr: 'Teyarett' }, isOpen: true },
    line: 'Teyarett, îlot B',
    driverNote: 'Porte bleue',
    location: { lat: 18.1265, lng: -15.9558 },
    isDefault: true,
  },
  pickup: {
    id: 's1',
    from: '2027-01-01T16:00:00Z',
    to: '2027-01-01T18:00:00Z',
    state: 'open',
    returnBy: '2027-01-02T19:00:00Z',
  },
  returnBy: '2027-01-02T19:00:00Z',
  laundryDueAt: '2027-01-02T14:00:00Z',
  bagLetters: [],
  driver: null,
  laundry: null,
  price: {
    kind: 'estimate',
    lines: [{ category: { ar: 'دراعة', fr: 'Boubou' }, quantity: 4, unitPrice: 52, amount: 208 }],
    pieces: 19,
    itemsTotal: 638,
    deliveryFee: 0,
    discount: 0,
    adjustment: 0,
    total: 638,
  },
  laundryCost: 600,
  margin: 38,
  paymentStatus: 'unpaid',
  payments: [],
  issues: [],
  actions: ['dispatch', 'edit', 'cancel', 'correct'],
  pickupCode: '4196',
  version: 'v1',
  lateReason: null,
  problems: [],
  ...more,
});
const washing = {
  status: 'washing',
  actions: ['correct'],
  laundry: { id: 'l1', name: 'En-Nour', load: 86, capacity: 150, acceptingJobs: true },
};

let current = order();
let lists: URL[] = [];
let writes: { path: string; headers: Headers; body: Record<string, unknown> }[] = [];
const keep = async (request: Request) => {
  writes.push({
    path: new URL(request.url).pathname.replace('/v1/admin/orders/id-TY-2481', ''),
    headers: request.headers,
    body: (await request.json()) as Record<string, unknown>,
  });
};
const refuse = (status: number, code: string, errors?: Record<string, string[]>) =>
  HttpResponse.json({ code, errors, traceId: 'trace-1' }, { status });

const api = setupServer(
  mock.get('*/v1/auth/admin/session', () =>
    HttpResponse.json({
      userId: 'u1',
      fullName: 'Aïcha',
      role: 'dispatcher',
      permissions,
      csrfToken: 'csrf',
    }),
  ),
  mock.get('*/v1/admin/laundries', () => HttpResponse.json([])),
  mock.get('*/v1/admin/orders', ({ request }) => {
    const url = new URL(request.url);
    // The alert over every page asks for the late ones too: it is not this page's list.
    if (url.searchParams.get('limit') !== '100') lists.push(url);
    if (url.searchParams.get('cursor'))
      return HttpResponse.json({ items: [row('TY-2470')], nextCursor: null });
    return HttpResponse.json({
      items: [
        row('TY-2481'),
        row('TY-2476', {
          status: 'washing',
          total: 934,
          totalIsFinal: true,
          laundry: 'En-Nour',
          late: true,
          lateReason: 'not_ready',
        }),
        row('TY-2466', { onHold: true, total: null }),
      ],
      nextCursor: '2466',
    });
  }),
  mock.get('*/v1/admin/orders/id-TY-2481', () => HttpResponse.json(current)),
  mock.get('*/v1/admin/orders/id-TY-2481/dispatch-options', () =>
    HttpResponse.json({
      laundries: [
        { id: 'l1', name: 'En-Nour', load: 148, capacity: 150, acceptingJobs: true },
        { id: 'l2', name: 'Al Baraka', load: 92, capacity: 100, acceptingJobs: true },
      ],
      drivers: [
        { id: 'd1', name: 'Sidi Brahim', onDuty: true, stopsThatDay: 5, servesZone: true },
        { id: 'd2', name: 'Moussa Ba', onDuty: false, stopsThatDay: 1, servesZone: true },
      ],
      piecesExpected: 19,
    }),
  ),
  mock.get('*/v1/admin/orders/id-TY-2481/events', () =>
    HttpResponse.json([
      {
        id: 'e1',
        type: 'placed',
        fromStatus: null,
        toStatus: 'placed',
        actor: 'Mariem Ahmed',
        actorKind: 'customer',
        data: {},
        at: '2026-12-31T10:00:00Z',
      },
      {
        id: 'e2',
        type: 'washing',
        fromStatus: 'placed',
        toStatus: 'washing',
        actor: 'Aïcha',
        actorKind: 'admin',
        data: { reason: 'Panne' },
        at: '2026-12-31T12:00:00Z',
      },
    ]),
  ),
  mock.get('*/v1/public/zones', () =>
    HttpResponse.json([
      { id: 'z1', code: 'teyarett', name: { ar: 'تيارت', fr: 'Teyarett' }, isOpen: true },
      { id: 'z2', code: 'ksar', name: { ar: 'لكصر', fr: 'Ksar' }, isOpen: false },
    ]),
  ),
  mock.get('*/v1/admin/slots', () =>
    HttpResponse.json([
      {
        day: '2027-01-01',
        slots: [
          { ...order().pickup, state: 'full' },
          { ...order().pickup, id: 's2', from: '2027-01-01T18:00:00Z', to: '2027-01-01T20:00:00Z' },
          {
            ...order().pickup,
            id: 's3',
            from: '2027-01-01T12:00:00Z',
            to: '2027-01-01T14:00:00Z',
            state: 'full',
          },
        ],
      },
    ]),
  ),
  mock.get('*/v1/public/categories', () =>
    HttpResponse.json([
      { id: 'c1', code: 'boubou', name: { ar: 'دراعة', fr: 'Boubou' }, icon: 'boubou', price: 52 },
    ]),
  ),
);

beforeAll(() => api.listen());
afterEach(async () => {
  api.resetHandlers();
  current = order();
  permissions = dispatcher;
  lists = [];
  writes = [];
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
const panel = async () => within(await screen.findByRole('complementary'));
const click = (name: string | RegExp) => fireEvent.click(screen.getByRole('button', { name }));
const type = (label: string, value: string) =>
  fireEvent.change(screen.getByLabelText(label), { target: { value } });
const answer = (path: string, reply: () => Response) =>
  api.use(
    mock.post(`*/v1/admin/orders/id-TY-2481${path}`, async ({ request }) => {
      await keep(request);
      return reply();
    }),
  );

test('the table shows the words of the design, and the total is grey until it is final', async () => {
  open('/orders');

  const table = within(await screen.findByRole('table'));
  expect(table.getAllByRole('row')).toHaveLength(4);
  expect(table.getByText('À envoyer')).toBeTruthy();
  expect(table.getByText('Lavage')).toBeTruthy();
  expect(table.getByText('Problème')).toBeTruthy();
  expect(table.getByText('En retard')).toBeTruthy();
  expect(table.getByText('L’heure « prêt à la laverie » est passée')).toBeTruthy();
  expect(table.getByText('638').className).toContain('text-muted');
  expect(table.getByText('934').className).not.toContain('text-muted');

  click('Afficher plus');
  expect(await screen.findByText('TY-2470')).toBeTruthy();
});

test('filters and search live in the address', async () => {
  const router = open('/orders?status=onTheWay');
  await screen.findByRole('table');
  expect(lists[0]?.searchParams.get('status')).toBe('dispatched,pickup_en_route,picked_up');

  type('Rechercher', '45 00');
  await waitFor(() => expect(router.state.location.search).toContain('q=45+00'));
  await waitFor(() => expect(lists.at(-1)?.searchParams.get('q')).toBe('45 00'));
  expect(router.state.location.search).toContain('status=onTheWay');
});

test('an order opens from its line, shows both prices, and Escape closes it', async () => {
  const router = open('/orders');
  fireEvent.click(await screen.findByRole('button', { name: 'TY-2481' }));

  const side = await panel();
  expect(await side.findByText('638 MRU')).toBeTruthy();
  expect(side.getByText('600 MRU')).toBeTruthy();
  expect(side.getByText('38 MRU')).toBeTruthy();
  expect(side.getByText(/16h – 18h/)).toBeTruthy();
  expect(router.state.location.search).toBe('?order=TY-2481');

  fireEvent.keyDown(document.body, { key: 'Escape' });
  await waitFor(() => expect(screen.queryByRole('complementary')).toBeNull());
});

test('sending takes the best choices, the version and a key, then shows the answer', async () => {
  answer('/dispatch', () =>
    HttpResponse.json(
      order({ status: 'dispatched', driver: 'Sidi Brahim', actions: ['correct'], version: 'v2' }),
    ),
  );
  open('/orders?order=TY-2481');
  fireEvent.click(await screen.findByRole('radio', { name: /Al Baraka/ }));
  click('Envoyer à la laverie');

  const side = await panel();
  expect(await side.findByText('Sidi Brahim')).toBeTruthy();
  expect(side.queryByText('Choisir la laverie')).toBeNull();
  expect(writes[0]?.body).toEqual({ laundryId: 'l2', driverId: 'd1', acceptOverCapacity: false });
  expect(writes[0]?.headers.get('If-Match')).toBe('v1');
  expect(writes[0]?.headers.get('Idempotency-Key')).toBeTruthy();
  expect(writes[0]?.headers.get('X-CSRF-Token')).toBe('csrf');
});

test('a full laundry is a question, and yes sends anyway', async () => {
  answer('/dispatch', () =>
    writes.at(-1)?.body.acceptOverCapacity
      ? HttpResponse.json(order({ status: 'dispatched', actions: [] }))
      : refuse(409, 'laundry_over_capacity'),
  );
  open('/orders?order=TY-2481');
  fireEvent.click(await screen.findByRole('button', { name: 'Envoyer à la laverie' }));

  expect(await screen.findByText('En-Nour est à 148 sur 150. Envoyer 19 pièces de plus ?')).toBeTruthy();
  click('Envoyer quand même');
  await waitFor(() => expect(screen.queryByText('Envoyer quand même')).toBeNull());
  expect(writes).toHaveLength(2);
  expect(writes[0]?.headers.get('Idempotency-Key')).not.toBe(writes[1]?.headers.get('Idempotency-Key'));
});

test('when someone else changed the order, it says so and reads it again', async () => {
  answer('/dispatch', () => {
    current = order({ version: 'v2' });
    return refuse(412, 'version_conflict');
  });
  open('/orders?order=TY-2481');
  fireEvent.click(await screen.findByRole('button', { name: 'Envoyer à la laverie' }));

  expect(await screen.findByText(/Quelqu’un vient de modifier/)).toBeTruthy();
  await waitFor(() => {
    click('Envoyer à la laverie');
    expect(writes.at(-1)?.headers.get('If-Match')).toBe('v2');
  });
});

test('cancelling asks for a reason, and the note can be changed', async () => {
  answer('/cancel', () => HttpResponse.json(order({ status: 'cancelled', actions: [] })));
  api.use(
    mock.patch('*/v1/admin/orders/id-TY-2481', async ({ request }) => {
      await keep(request);
      return HttpResponse.json(order({ version: 'v2' }));
    }),
  );
  open('/orders?order=TY-2481');
  fireEvent.click(await screen.findByRole('button', { name: 'Modifier ou annuler' }));
  type('Note pour le livreur', '');
  click('Enregistrer');
  await waitFor(() => expect(screen.queryByRole('dialog')).toBeNull());
  expect(writes[0]?.body).toEqual({ driverNote: null });

  click('Modifier ou annuler');
  click('Annuler la commande TY-2481');
  expect(screen.getByText('Champ obligatoire')).toBeTruthy();
  type('Raison de l’annulation', 'Client injoignable');
  click('Annuler la commande TY-2481');

  const side = await panel();
  expect(await side.findByText('Annulée')).toBeTruthy();
  expect(writes[1]?.body).toEqual({ reason: 'Client injoignable' });
});

test('a correction asks for the count or the payment only when it is missing', async () => {
  current = order({ ...washing, price: { ...order().price, kind: 'final' } });
  answer('/transition', () =>
    (writes.at(-1)?.body.payment as { amount: number } | undefined)?.amount === 638
      ? HttpResponse.json(order({ status: 'delivered', paymentStatus: 'paid', actions: [] }))
      : refuse(400, 'validation_failed', { 'payment.amount': ['must_equal:638'] }),
  );
  open('/orders?order=TY-2481');
  fireEvent.click(await screen.findByRole('button', { name: 'Corriger l’état' }));
  type('État réel', 'delivered');
  expect(screen.queryByText('Pièces comptées')).toBeNull();
  type('Montant reçu (MRU)', '600');
  type('Raison', 'Téléphone éteint');
  click('Corriger');

  expect(await screen.findByText('Le montant attendu est 638 MRU')).toBeTruthy();
  type('Montant reçu (MRU)', '638');
  click('Corriger');
  expect(await (await panel()).findByText('Payée')).toBeTruthy();
});

test('a count can be typed for a laundry whose phone is dead', async () => {
  current = order({ ...washing, status: 'at_laundry' });
  answer('/transition', () => HttpResponse.json(order(washing)));
  open('/orders?order=TY-2481');
  fireEvent.click(await screen.findByRole('button', { name: 'Corriger l’état' }));
  type('État réel', 'washing');
  fireEvent.change(await screen.findByLabelText('Boubou'), { target: { value: '4' } });
  type('Raison', 'Panne');
  click('Corriger');

  await waitFor(() =>
    expect(writes[0]?.body).toEqual({
      to: 'washing',
      reason: 'Panne',
      items: [{ categoryId: 'c1', quantity: 4 }],
    }),
  );
});

test('the panel says whose turn it is, what went wrong, and lets the order go on', async () => {
  current = order({
    ...washing,
    onHold: true,
    actions: ['release'],
    problems: [
      {
        id: 'p1',
        number: 118,
        type: 'wrong_bag',
        source: 'driver',
        reason: 'bag_mismatch',
        note: 'Il manque le sac B',
        photos: 1,
        createdAt: '2027-01-01T17:00:00Z',
      },
    ],
  });
  answer('/release', () => HttpResponse.json(order(washing)));
  open('/orders?order=TY-2481');
  const side = await panel();
  expect(await side.findByText(/réglez le problème ci-dessous/)).toBeTruthy();
  expect(side.getByText('Il manque le sac B')).toBeTruthy();
  expect(side.getByText(/1 photo/)).toBeTruthy();

  type('Ce que vous avez décidé (facultatif)', 'Retrouvé');
  click('Problème réglé, continuer');
  expect(await side.findByText(/En-Nour lave, puis touche/)).toBeTruthy();
  expect(side.queryByText('Il manque le sac B')).toBeNull();
  expect(writes[0]?.body).toEqual({ note: 'Retrouvé' });
});

test('a pickup that did not work asks for a driver again', async () => {
  current = order({ status: 'dispatched', lateReason: 'no_driver', actions: ['dispatch'] });
  open('/orders?order=TY-2481');
  const side = await panel();
  expect(await side.findByText('Aucun livreur sur cette commande')).toBeTruthy();
  expect(side.getByText('À replanifier')).toBeTruthy();
  expect(side.queryByText(/En retard/)).toBeNull();
  expect(await side.findByRole('button', { name: 'Envoyer à la laverie' })).toBeTruthy();
});

test('only the buttons the API allows are shown, and the history says who and why', async () => {
  permissions = ['orders.read'];
  current = order({ actions: [] });
  open('/orders?order=TY-2481');
  const side = await panel();
  await side.findByText('638 MRU');

  expect(side.queryByText('Envoyer à la laverie')).toBeNull();
  expect(side.queryByText('Modifier ou annuler')).toBeNull();
  expect(side.queryByText('Corriger l’état')).toBeNull();
  fireEvent.click(side.getByRole('button', { name: /Historique/ }));
  expect(await side.findByText('Panne')).toBeTruthy();
  expect(side.getByText('Aïcha')).toBeTruthy();
});

test('a list that fails can be tried again, and an unknown code says so', async () => {
  let down = true;
  api.use(
    mock.get('*/v1/admin/orders', () =>
      down ? refuse(500, 'internal_error') : HttpResponse.json({ items: [], nextCursor: null }),
    ),
  );
  open('/orders');
  expect(await screen.findByText('trace-1')).toBeTruthy();
  down = false;
  click('↻');
  expect(await screen.findByText('Aucune commande ici.')).toBeTruthy();
});

test('Arabic keeps the same page, mirrored', async () => {
  await i18n.changeLanguage('ar');
  open('/orders?order=TY-2481');

  expect(await screen.findByRole('button', { name: 'إرسال إلى المغسلة' })).toBeTruthy();
  expect(screen.getByText(/دورك: اختر مغسلة/)).toBeTruthy();
  expect(screen.getAllByText('للإرسال').length).toBeGreaterThan(0);
  expect(screen.getByText('5 مهام')).toBeTruthy();
});

test('the panel shows the code to read aloud, and moves the pickup to a free window', async () => {
  api.use(
    mock.patch('*/v1/admin/orders/id-TY-2481', async ({ request }) => {
      await keep(request);
      return refuse(400, 'validation_failed', { slotId: ['full'] });
    }),
  );
  open('/orders?order=TY-2481');
  expect(await screen.findByText('4196')).toBeTruthy();
  click('Modifier ou annuler');

  const windows = await screen.findByLabelText('Créneau de collecte');
  await within(windows).findByRole('option', { name: /18h – 20h/ });
  expect(
    (within(windows).getByRole('option', { name: /12h – 14h · complet/ }) as HTMLOptionElement).disabled,
  ).toBe(true);
  type('Créneau de collecte', 's2');
  click('Enregistrer');

  expect(await screen.findByText('Choisissez un créneau libre')).toBeTruthy();
  expect(writes[0]?.body).toEqual({ slotId: 's2', driverNote: 'Porte bleue' });
});

const takeOrder = (reply: () => Response) =>
  api.use(
    mock.post('*/v1/admin/orders', async ({ request }) => {
      await keep(request);
      return reply();
    }),
  );

test('a known phone fills the address, and the new order opens with its code', async () => {
  takeOrder(() => HttpResponse.json(order(), { status: 201 }));
  const router = open('/orders/new');
  fireEvent.change(await screen.findByLabelText('Téléphone'), { target: { value: '45 00 00 00' } });

  expect(await screen.findByDisplayValue('Teyarett, îlot B')).toBeTruthy();
  expect(screen.getByDisplayValue('Mariem Ahmed')).toBeTruthy();
  expect(lists.at(-1)?.searchParams.get('q')).toBe('+22245000000');
  await screen.findByRole('option', { name: /18h – 20h/ });
  type('Créneau de collecte', 's2');
  type('Sacs', '2');
  type('Boubou', '4');
  fireEvent.click(screen.getByLabelText('Blanc à part'));
  click('Créer la commande');

  await waitFor(() => expect(router.state.location.search).toBe('?order=TY-2481'));
  expect(writes[0]?.body).toEqual({
    customerName: 'Mariem Ahmed',
    customerPhone: '+22245000000',
    address: {
      kind: 'home',
      label: 'Maison',
      zoneId: 'z1',
      line: 'Teyarett, îlot B',
      driverNote: 'Porte bleue',
      location: { lat: 18.1265, lng: -15.9558 },
    },
    slotId: 's2',
    bags: 2,
    estimate: [{ categoryId: 'c1', quantity: 4 }],
    separateWhites: true,
    lightStarch: false,
    paymentMethod: 'cash',
  });
  expect(writes[0]?.headers.get('Idempotency-Key')).toBeTruthy();
  expect(await screen.findByText('4196')).toBeTruthy();
});

test('a new customer: what is missing is named, and so is a pin outside the district', async () => {
  api.use(mock.get('*/v1/admin/orders', () => HttpResponse.json({ items: [], nextCursor: null })));
  takeOrder(() => refuse(400, 'validation_failed', { 'address.location': ['outside_zone'] }));
  open('/orders/new');
  await screen.findByLabelText('Téléphone');
  click('Créer la commande');
  expect(await screen.findByText('8 chiffres, commençant par 2, 3 ou 4')).toBeTruthy();
  expect(screen.getByText('Choisissez un quartier ouvert')).toBeTruthy();
  expect(writes).toHaveLength(0);

  type('Téléphone', '+222 45 00 00 01');
  expect(await screen.findByText('Nouveau client.')).toBeTruthy();
  type('Nom', 'Salka');
  type('Quartier', 'z1');
  type('Adresse', 'Rue 42');
  type('Position', 'https://maps.google.com/?q=18.2000,-15.9558');
  type('Créneau de collecte', 's2');
  click('Créer la commande');

  expect(await screen.findByText('Cette position est en dehors du quartier choisi.')).toBeTruthy();
});

test('finance reads the orders but takes none by phone', async () => {
  permissions = ['orders.read'];
  open('/orders');
  await screen.findByRole('table');
  expect(screen.queryByRole('button', { name: 'Nouvelle commande' })).toBeNull();
});
