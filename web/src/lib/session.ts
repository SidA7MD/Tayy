import { useEffect } from 'react';
import { getGetAdminSessionQueryKey, useGetAdminSession } from '@/api/generated/sign-in/sign-in';
import type { AdminSession } from '@/api/generated/thiyabiAPI.schemas';
import { setCsrf } from '@/api/http';

export const sessionKey = getGetAdminSessionQueryKey();

/** The signed-in admin. The page reads it once on load; changes then send its CSRF token. */
export function useSession() {
  const session = useGetAdminSession({ query: { retry: false, staleTime: 5 * 60_000 } });
  useEffect(() => {
    if (session.data) setCsrf(session.data.csrfToken);
  }, [session.data]);
  return session;
}

/** Hiding is only comfort: the API checks the same permission on every operation. */
export const can = (session: AdminSession | undefined, permission: string) =>
  session?.permissions.includes(permission) ?? false;
