import { useQueryClient } from '@tanstack/react-query';
import { useTranslation } from 'react-i18next';
import { Navigate, NavLink, Outlet, useLocation, useNavigate } from 'react-router';
import { adminLogout } from '@/api/generated/sign-in/sign-in';
import { ApiError } from '@/api/http';
import { can, useSession } from '@/lib/session';
import { Button, Problem } from '@/ui/controls';
import { type Section, sections } from './sections';

/** Every page behind sign-in. Without a session, sign-in first, then back to the page asked for. */
export function RequireSession() {
  const { t } = useTranslation();
  const session = useSession();
  const location = useLocation();

  if (session.isPending) return <main className="min-h-screen bg-page" aria-busy="true" />;
  if (session.error instanceof ApiError && session.error.status === 401) {
    return <Navigate to="/sign-in" replace state={{ from: location.pathname + location.search }} />;
  }
  if (session.error) {
    return (
      <main className="min-h-screen bg-page p-6">
        <Problem
          message={t('errors.unknown')}
          traceId={session.error.traceId}
          onRetry={() => void session.refetch()}
        />
      </main>
    );
  }
  return <Layout />;
}

function Layout() {
  const { t, i18n } = useTranslation();
  const { data: session } = useSession();
  const navigate = useNavigate();
  const queries = useQueryClient();

  const signOut = async () => {
    await adminLogout().catch(() => undefined); // signed out on the server or already expired: leave anyway
    queries.clear();
    navigate('/sign-in', { replace: true });
  };

  return (
    <div className="flex min-h-screen bg-page text-navy">
      <nav className="w-64 shrink-0 border-line border-e bg-navy p-4 text-card">
        <p className="px-3 py-2 font-semibold text-xl">طيّ · Tayy</p>
        <ul className="mt-6 space-y-1">
          {sections
            .filter((section) => can(session, section.permission))
            .map((section) => (
              <li key={section.key}>
                <NavLink
                  to={section.path}
                  className={({ isActive }) =>
                    `block rounded-control px-3 py-2 ${isActive ? 'bg-navy-raised text-amber' : 'hover:bg-navy-raised'}`
                  }
                >
                  {t(`sections.${section.key}`)}
                </NavLink>
              </li>
            ))}
        </ul>
      </nav>
      <div className="flex min-w-0 flex-1 flex-col">
        <header className="flex items-center justify-end gap-2 border-line border-b bg-card px-6 py-3">
          <p className="me-auto text-muted">
            {t('shell.connected', { role: t(`roles.${session?.role}`) })} · {session?.fullName}
          </p>
          <Button tone="quiet" onClick={() => void i18n.changeLanguage(i18n.language === 'ar' ? 'fr' : 'ar')}>
            {t('common.otherLanguage')}
          </Button>
          <Button tone="quiet" onClick={() => void signOut()}>
            {t('shell.signOut')}
          </Button>
        </header>
        <main className="flex-1 p-6">
          <Outlet />
        </main>
      </div>
    </div>
  );
}

/** A section's page, or the refusal when the role lacks its permission (the API refuses anyway). */
export function SectionPage({ section }: { section: Section }) {
  const { t } = useTranslation();
  const { data: session } = useSession();
  if (!can(session, section.permission)) {
    return <p className="rounded-card border border-line bg-card p-6">{t('shell.forbidden')}</p>;
  }
  return (
    <section>
      <h1 className="font-semibold text-2xl">{t(`sections.${section.key}`)}</h1>
      <p className="mt-2 text-muted">{t('shell.comingIn', { phase: section.phase })}</p>
    </section>
  );
}
