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
/** The version that came with an answer, to send back in If-Match (docs/03-api.md, "Two people, one order"). */
const versions = new WeakMap<object, string>();
export const versionOf = (answer: object) => versions.get(answer);

export async function http<T>(url: string, init: RequestInit = {}): Promise<T> {
  const headers = new Headers(init.headers);
  if (init.method && init.method !== 'GET') headers.set('X-CSRF-Token', csrf);
  // Absolute, from the page's own address: the same request in the browser and in tests.
  const res = await fetch(new URL(`/v1${url}`, window.location.origin), {
    ...init,
    headers,
    credentials: 'same-origin',
  });
  if (res.status === 204) return undefined as T;
  const body = await res.json().catch(() => null);
  if (!res.ok) throw new ApiError(res.status, body?.code ?? 'unknown', body?.traceId, body?.errors);
  // A proxy that compresses marks the version as its own: W/"abc" or "abc-gzip" is still "abc".
  const etag = res.headers
    .get('ETag')
    ?.replace(/^W\//, '')
    .replace(/-(gzip|zstd|br)"$/, '"');
  if (etag && body && typeof body === 'object') versions.set(body, etag);
  return body as T;
}
