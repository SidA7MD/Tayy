import { fireEvent, render, screen } from '@testing-library/react';
import './i18n';
import { Home } from './home';

test('the page turns from French to Arabic and mirrors', async () => {
  render(<Home />);
  // Testing Library reads a no-break space as an ordinary one. format.test.ts checks the exact character.
  expect(screen.getByText('22 560 MRU')).toBeTruthy();
  expect(document.documentElement.dir).toBe('ltr');

  fireEvent.click(screen.getByRole('button', { name: 'العربية' }));

  expect(await screen.findByText('22 560 أوقية')).toBeTruthy();
  expect(screen.getByText('الأربعاء، 30 ديسمبر')).toBeTruthy();
  expect(document.documentElement.dir).toBe('rtl');
});
