import { zodResolver } from '@hookform/resolvers/zod';
import { useQueryClient } from '@tanstack/react-query';
import { useState } from 'react';
import { useForm } from 'react-hook-form';
import { useTranslation } from 'react-i18next';
import { Navigate, useLocation, useNavigate } from 'react-router';
import { z } from 'zod';
import { adminLogin, adminMfa } from '@/api/generated/sign-in/sign-in';
import { ApiError, setCsrf } from '@/api/http';
import { sessionKey } from '@/lib/session';
import { Button, Field } from '@/ui/controls';

type Arrival = { from?: string; mfaToken?: string };

const passwordStep = z.object({ email: z.email(), password: z.string().min(1) });
const codeStep = z.object({ code: z.string().regex(/^[0-9]{6}$/) });

/** The message for a refusal: the API's code, translated. Anything unexpected shows its trace id. */
function useRefusal() {
  const { t } = useTranslation();
  const [refusal, setRefusal] = useState<{ message: string; traceId?: string }>();
  const fail = (error: unknown) => {
    const code = error instanceof ApiError ? error.code : 'unknown';
    const known = t(`errors.${code}`, { defaultValue: '' });
    setRefusal({
      message: known || t('errors.unknown'),
      traceId: known ? undefined : (error as ApiError)?.traceId,
    });
  };
  return { refusal, fail, clear: () => setRefusal(undefined) };
}

function Card({ title, children }: { title: string; children: React.ReactNode }) {
  const { t, i18n } = useTranslation();
  return (
    <main className="grid min-h-screen place-items-center bg-page p-6 text-navy">
      <section className="w-full max-w-sm rounded-card border border-line bg-card p-6">
        <div className="flex items-center justify-between">
          <p className="font-semibold text-xl">طيّ · Tayy</p>
          <Button tone="quiet" onClick={() => void i18n.changeLanguage(i18n.language === 'ar' ? 'fr' : 'ar')}>
            {t('common.otherLanguage')}
          </Button>
        </div>
        <h1 className="mt-6 font-semibold text-2xl">{title}</h1>
        {children}
      </section>
    </main>
  );
}

function RefusalText({ refusal }: { refusal?: { message: string; traceId?: string } }) {
  if (!refusal) return null;
  return (
    <div role="alert" className="mt-4 text-red-700 text-sm">
      <p>{refusal.message}</p>
      {refusal.traceId ? <p className="mt-1 text-muted text-xs">{refusal.traceId}</p> : null}
    </div>
  );
}

export function SignInPage() {
  const { t } = useTranslation();
  const navigate = useNavigate();
  const from = (useLocation().state as Arrival | null)?.from;
  const { refusal, fail, clear } = useRefusal();
  const form = useForm({ resolver: zodResolver(passwordStep), defaultValues: { email: '', password: '' } });

  const submit = form.handleSubmit(async (values) => {
    clear();
    try {
      const { mfaToken } = await adminLogin(values);
      navigate('/sign-in/code', { state: { from, mfaToken } satisfies Arrival });
    } catch (error) {
      fail(error);
    }
  });

  return (
    <Card title={t('signIn.title')}>
      <form className="mt-6 space-y-4" onSubmit={submit} noValidate>
        <Field
          label={t('signIn.email')}
          type="email"
          autoComplete="username"
          dir="ltr"
          error={form.formState.errors.email && t('signIn.emailWrong')}
          {...form.register('email')}
        />
        <Field
          label={t('signIn.password')}
          type="password"
          autoComplete="current-password"
          dir="ltr"
          error={form.formState.errors.password && t('signIn.required')}
          {...form.register('password')}
        />
        <Button type="submit" className="w-full" disabled={form.formState.isSubmitting}>
          {t('signIn.next')}
        </Button>
      </form>
      <RefusalText refusal={refusal} />
    </Card>
  );
}

export function CodePage() {
  const { t } = useTranslation();
  const navigate = useNavigate();
  const queries = useQueryClient();
  const arrival = useLocation().state as Arrival | null;
  const { refusal, fail, clear } = useRefusal();
  const form = useForm({ resolver: zodResolver(codeStep), defaultValues: { code: '' } });

  // The password step hands over its token in memory only; a reload starts again.
  if (!arrival?.mfaToken) return <Navigate to="/sign-in" replace />;
  const mfaToken = arrival.mfaToken;

  const submit = form.handleSubmit(async ({ code }) => {
    clear();
    try {
      const session = await adminMfa({ mfaToken, code });
      setCsrf(session.csrfToken);
      queries.setQueryData(sessionKey, session);
      navigate(arrival.from ?? '/', { replace: true });
    } catch (error) {
      if (error instanceof ApiError && error.code === 'mfa_invalid') form.reset();
      fail(error);
    }
  });

  return (
    <Card title={t('signIn.codeTitle')}>
      <p className="mt-2 text-muted">{t('signIn.codeHint')}</p>
      <form className="mt-6 space-y-4" onSubmit={submit} noValidate>
        <Field
          label={t('signIn.code')}
          inputMode="numeric"
          autoComplete="one-time-code"
          maxLength={6}
          dir="ltr"
          className="[&_input]:text-center [&_input]:text-2xl [&_input]:tracking-[0.5em]"
          error={form.formState.errors.code && t('signIn.codeWrong')}
          {...form.register('code')}
        />
        <Button type="submit" className="w-full" disabled={form.formState.isSubmitting}>
          {t('signIn.enter')}
        </Button>
      </form>
      <RefusalText refusal={refusal} />
    </Card>
  );
}
