import { useQueryClient } from '@tanstack/react-query';
import { Suspense } from 'react';
import { useTranslation } from 'react-i18next';
import { Link, Navigate, Outlet, useLocation, useNavigate } from 'react-router';
import { adminLogout } from '@/api/generated/sign-in/sign-in';
import { ApiError } from '@/api/http';
import logo from '@/brand/horizontal-dark.svg';
import { can, useSession } from '@/lib/session';
import { Problem } from '@/ui/controls';
import { PageHeader } from '@/ui/page-header';
import { LateAlert, NotReadyAlert, PlanAlert, ToSendAlert } from './late-alert';
import { builtPhase, type Section, sectionOf, sections } from './sections';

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
  const { t } = useTranslation();
  const { data: session } = useSession();
  const { pathname } = useLocation();
  const navigate = useNavigate();
  const queries = useQueryClient();

  const signOut = async () => {
    await adminLogout().catch(() => undefined); // signed out on the server or already expired: leave anyway
    queries.clear();
    navigate('/sign-in', { replace: true });
  };

  return (
    <div className="flex min-h-screen bg-page text-navy">
      <nav className="sticky top-0 flex h-screen w-44 shrink-0 flex-col overflow-y-auto bg-navy p-3 text-card">
        <img src={logo} alt="ثيابي · Thiyabi" className="mx-auto mt-2 h-14" />
        <ul className="mt-6 space-y-1">
          {sections
            .filter((section) => section.phase <= builtPhase && can(session, section.permission))
            .map((section) => {
              // A section may hold several pages: /app-control/plan still lights "Contrôle de l'application".
              const first = pathname.split('/')[1] ?? '';
              const here = (sectionOf[first] ?? first) === section.path.split('/')[1];
              return (
                <li key={section.key}>
                  <Link
                    to={section.path}
                    aria-current={here ? 'page' : undefined}
                    className={`block rounded-control px-3 py-2 text-sm ${here ? 'bg-amber font-semibold text-navy' : 'hover:bg-navy-raised'}`}
                  >
                    {t(`sections.${section.key}`)}
                  </Link>
                </li>
              );
            })}
        </ul>
        <div className="mt-auto px-3 pt-6 text-line text-xs">
          <p>{t('shell.connected', { role: t(`roles.${session?.role}`) })}</p>
          <p>
            <bdi>{session?.fullName}</bdi>
          </p>
          <button type="button" className="mt-2 py-1 underline" onClick={() => void signOut()}>
            {t('shell.signOut')}
          </button>
        </div>
      </nav>
      <main className="min-w-0 flex-1 p-6">
        {can(session, 'orders.read') ? <LateAlert /> : null}
        {can(session, 'settings.manage') ? <PlanAlert /> : null}
        {can(session, 'orders.dispatch') ? <ToSendAlert /> : null}
        {can(session, 'orders.dispatch') ? <NotReadyAlert /> : null}
        <Suspense fallback={<div aria-busy="true" />}>
          <Outlet />
        </Suspense>
      </main>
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
      <PageHeader title={t(`sections.${section.key}`)} />
      <p className="mt-2 text-muted">{t('shell.comingIn', { phase: section.phase })}</p>
    </section>
  );
}
