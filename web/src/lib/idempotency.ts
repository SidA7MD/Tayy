import { useRef } from 'react';

/**
 * The Idempotency-Key of a write. Sending the same content again after a lost answer uses the same key, so nothing
 * happens twice; other content, or a new action after a success, gets a new one.
 */
export function useIdempotency() {
  const last = useRef<{ content: string; key: string }>(undefined);
  return {
    headers(content: unknown): Record<string, string> {
      const text = JSON.stringify(content);
      if (last.current?.content !== text) last.current = { content: text, key: crypto.randomUUID() };
      return { 'Idempotency-Key': last.current.key };
    },
    done() {
      last.current = undefined;
    },
  };
}
