export class ApiError extends Error {
  constructor(
    readonly status: number,
    readonly code: string,
    readonly traceId?: string,
    readonly fields?: Record<string, string[]>,
  ) {
    super(code);
  }
}
let csrf = '';
export const setCsrf = (t: string) => {
  csrf = t;
};
export async function http<T>(url: string, init: RequestInit = {}): Promise<T> {
  const headers = new Headers(init.headers);
  if (init.method && init.method !== 'GET') headers.set('X-CSRF-Token', csrf);
  const res = await fetch(`/v1${url}`, { ...init, headers, credentials: 'same-origin' });
  if (res.status === 204) return undefined as T;
  const body = await res.json().catch(() => null);
  if (!res.ok) throw new ApiError(res.status, body?.code ?? 'unknown', body?.traceId, body?.errors);
  return body as T;
}
