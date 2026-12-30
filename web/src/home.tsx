import { useTranslation } from 'react-i18next';
import { formatDay, formatMoney, type Locale } from '@/lib/format';

// Replace this page in phase 1. It only proves that colors, font, languages and formats work together.
export function Home() {
  const { t, i18n } = useTranslation();
  const locale = i18n.language as Locale;
  return (
    <main className="min-h-screen bg-page p-6 text-navy">
      <section className="mx-auto max-w-lg rounded-card border border-line bg-card p-6">
        <h1 className="font-semibold text-2xl">طيّ · Tayy</h1>
        <p className="mt-2 text-muted">{t('home.ready')}</p>
        <p className="mt-6 font-bold text-3xl">{formatMoney(22560, locale)}</p>
        <p className="mt-1 text-muted">{formatDay('2026-12-30T12:00:00Z', locale)}</p>
        <button
          type="button"
          className="mt-6 rounded-control bg-amber px-5 py-3 font-semibold"
          onClick={() => void i18n.changeLanguage(locale === 'ar' ? 'fr' : 'ar')}
        >
          {t('common.otherLanguage')}
        </button>
      </section>
    </main>
  );
}
