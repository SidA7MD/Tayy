import type { ButtonHTMLAttributes, InputHTMLAttributes, ReactNode } from 'react';
import { useId } from 'react';

type ButtonProps = ButtonHTMLAttributes<HTMLButtonElement> & { tone?: 'primary' | 'quiet' };

export function Button({ tone = 'primary', className = '', type = 'button', ...props }: ButtonProps) {
  const look =
    tone === 'primary'
      ? 'bg-amber px-5 py-3 font-semibold text-navy disabled:opacity-60'
      : 'px-3 py-2 text-muted hover:text-navy';
  return <button type={type} className={`rounded-control ${look} ${className}`} {...props} />;
}

type FieldProps = InputHTMLAttributes<HTMLInputElement> & { label: string; error?: ReactNode };

export function Field({ label, error, className = '', ...props }: FieldProps) {
  const id = useId();
  return (
    <div className={className}>
      <label htmlFor={id} className="block font-medium text-sm">
        {label}
      </label>
      <input
        id={id}
        aria-invalid={error ? true : undefined}
        className="mt-1 w-full rounded-control border border-line bg-card px-4 py-3 text-navy outline-none focus:border-amber"
        {...props}
      />
      {error ? <p className="mt-1 text-red-700 text-sm">{error}</p> : null}
    </div>
  );
}

/** One sentence when something failed, with what to do and the trace id in small. */
export function Problem({
  message,
  traceId,
  onRetry,
}: {
  message: string;
  traceId?: string;
  onRetry?: () => void;
}) {
  return (
    <div role="alert" className="rounded-card border border-line bg-card p-4">
      <p>{message}</p>
      {onRetry ? (
        <Button tone="quiet" className="mt-2 ps-0" onClick={onRetry}>
          ↻
        </Button>
      ) : null}
      {traceId ? <p className="mt-2 text-muted text-xs">{traceId}</p> : null}
    </div>
  );
}
