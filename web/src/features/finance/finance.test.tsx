import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { fireEvent, render, screen, waitFor, within } from '@testing-library/react';
import { HttpResponse, http as mock } from 'msw';
import { setupServer } from 'msw/node';
import { createMemoryRouter, RouterProvider } from 'react-router';
import i18n from '@/i18n';
import { routes } from '@/routes';
import { lastCutoff } from './cutoff';

const waiting = {
  id: 'h1',
  driverName: 'Sidi Brahim',
  expected: 2340,
  declared: 2340,
  counted: null,
  difference: null,
  status: 'declared',
  declaredAt: '2026-12-30T20:30:00Z',
};
const payout = {
  id: 'p1',
  laundryName: 'En-Nour',
  cutoffAt: '2026-12-31T00:00:00Z',
  orders: 41,
  amount: 31200,
  status: 'prepared',
  reference: null,
  paidAt: null,
  payoutPhone: '+22245000401',
};
const payment = {
  id: 'y1',
  orderCode: 'TY-2481',
  customer: 'Mariem Ahmed',
  method: 'bankily',
  channel: 'door',
  amount: 638,
  reference: 'BK-77',
  status: 'pending',
  createdAt: '2026-12-30T16:20:00Z',
};
let writes: { path: string; body: unknown; key: string | null }[] = [];
const keep = async (request: Request) => {
  writes.push({
    path: new URL(request.url).pathname,
    body: await request.json(),
    key: request.headers.get('Idempotency-Key'),
  });
};

const api = setupServer(
  mock.get('*/v1/auth/admin/session', () =>
    HttpResponse.json({
      userId: 'u1',
      fullName: 'Aïcha',
      role: 'finance',
      permissions: ['finance.confirm'],
      csrfToken: 'csrf',
    }),
  ),
  mock.get('*/v1/admin/finance/summary', () =>
    HttpResponse.json({
      from: '2026-12-01',
      to: '2026-12-30',
      orders: 184,
      revenue: 99600,
      laundryCost: 93600,
      refunds: 52,
      cashShortage: 10,
      margin: 5938,
      cashWithDrivers: 2340,
      cashAtOffice: 12000,
      bankilyBalance: -500,
      owedToLaundries: 22560,
    }),
  ),
  mock.get('*/v1/admin/handovers', () => HttpResponse.json([waiting])),
  mock.get('*/v1/admin/payouts', () => HttpResponse.json({ items: [payout], nextCursor: null })),
  mock.get('*/v1/admin/payments', () => HttpResponse.json({ items: [payment], nextCursor: null })),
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
const type = (label: string | RegExp, value: string) =>
  fireEvent.change(screen.getByLabelText(label), { target: { value } });
const click = (name: string) => fireEvent.click(screen.getByRole('button', { name }));

test('the summary shows the margin, where the money is, and the file for the accountant', async () => {
  open('/finance');
  expect(await screen.findByText('5 938 MRU')).toBeTruthy();
  expect(screen.getByText('184 commandes livrées')).toBeTruthy();
  expect(screen.getByText('22 560 MRU')).toBeTruthy();
  const file = screen.getByRole('link', { name: 'Exporter (Excel)' }).getAttribute('href');
  expect(file).toMatch(/^\/v1\/admin\/finance\/export\?from=\d{4}-\d\d-01&to=\d{4}-\d\d-\d\d$/);
  const tabs = within(screen.getByRole('navigation', { name: 'Finances' }));
  await waitFor(() => expect(tabs.getAllByText('1')).toHaveLength(2));
});

test('a gap is shown before the cash is confirmed', async () => {
  api.use(
    mock.post('*/v1/admin/handovers/h1/confirm', async ({ request }) => {
      await keep(request);
      return HttpResponse.json({ ...waiting, counted: 2330, difference: -10, status: 'confirmed' });
    }),
  );
  open('/handovers');
  expect(await screen.findByText('Sidi Brahim')).toBeTruthy();
  const confirm = screen.getByRole('button', { name: 'Confirmer' }) as HTMLButtonElement;
  expect(confirm.disabled).toBe(true);
  type('Vous avez compté', '2330');
  expect(screen.getByText('Il manque 10 MRU')).toBeTruthy();
  fireEvent.click(confirm);
  await waitFor(() => expect(writes[0]?.body).toEqual({ counted: 2330 }));
  expect(writes[0]?.key).toBeTruthy();
});

test('Thursday: prepare until Wednesday midnight, then paste the reference', async () => {
  api.use(
    mock.post('*/v1/admin/payouts', async ({ request }) => {
      await keep(request);
      return HttpResponse.json([payout], { status: 201 });
    }),
    mock.post('*/v1/admin/payouts/p1/paid', async ({ request }) => {
      await keep(request);
      return HttpResponse.json({ ...payout, status: 'paid', reference: 'BK-1' });
    }),
  );
  open('/payouts');
  expect(await screen.findByText('mercredi 30 décembre')).toBeTruthy();
  click('Préparer les versements');
  await waitFor(() => expect(writes[0]?.body).toEqual({ cutoffAt: lastCutoff() }));
  click('Marquer comme payé');
  const dialog = await screen.findByRole('dialog');
  expect(within(dialog).getByText(/45\s00\s04\s01/)).toBeTruthy();
  fireEvent.change(within(dialog).getByLabelText('Référence Bankily'), { target: { value: ' BK-1 ' } });
  click('C’est envoyé');
  await waitFor(() => expect(writes[1]?.body).toEqual({ reference: 'BK-1' }));
});

test('the cutoff is the last Thursday at midnight, also on a Thursday', () => {
  expect(lastCutoff(new Date('2026-12-30T23:59:00Z'))).toBe('2026-12-24T00:00:00.000Z');
  expect(lastCutoff(new Date('2026-12-31T08:00:00Z'))).toBe('2026-12-31T00:00:00.000Z');
  expect(lastCutoff(new Date('2027-01-01T08:00:00Z'))).toBe('2026-12-31T00:00:00.000Z');
});

test('a transfer that is not on the statement makes the order unpaid again, after a question', async () => {
  api.use(
    mock.post('*/v1/admin/payments/y1/check', async ({ request }) => {
      await keep(request);
      return HttpResponse.json({ ...payment, status: 'failed' });
    }),
  );
  open('/payments');
  expect(await screen.findByText('BK-77')).toBeTruthy();
  click('Introuvable');
  expect(screen.getByText(/TY-2481 sera de nouveau à payer/)).toBeTruthy();
  expect(writes).toHaveLength(0);
  click('Oui, il est introuvable');
  await waitFor(() => expect(writes[0]?.body).toEqual({ found: false, note: null }));
});

test('a refund says why when it is too high', async () => {
  api.use(
    mock.get('*/v1/admin/payments', () =>
      HttpResponse.json({ items: [{ ...payment, status: 'confirmed' }], nextCursor: null }),
    ),
    mock.post('*/v1/admin/payments/y1/refund', async ({ request }) => {
      await keep(request);
      return HttpResponse.json({ code: 'refund_too_high' }, { status: 422 });
    }),
  );
  open('/payments');
  await screen.findByText('BK-77');
  click('Rembourser');
  type('Montant remboursé (MRU)', '638');
  type('Référence du transfert', 'BK-R');
  type('Raison', 'Pièce perdue');
  click('Enregistrer le remboursement');
  expect(await screen.findByText('C’est plus que ce qu’il reste à rembourser.')).toBeTruthy();
  expect(writes[0]?.body).toEqual({ amount: 638, reference: 'BK-R', reason: 'Pièce perdue' });
});
