import i18n from 'i18next';
import { initReactI18next } from 'react-i18next';
import ar from './locales/ar.json';
import fr from './locales/fr.json';

const KEY = 'thiyabi.language';

i18n.on('languageChanged', (language) => {
  document.documentElement.lang = language;
  document.documentElement.dir = i18n.dir(language);
  localStorage.setItem(KEY, language);
});

void i18n.use(initReactI18next).init({
  lng: localStorage.getItem(KEY) ?? 'fr',
  fallbackLng: 'fr',
  supportedLngs: ['fr', 'ar'],
  resources: { fr: { translation: fr }, ar: { translation: ar } },
  interpolation: { escapeValue: false },
});

export default i18n;
