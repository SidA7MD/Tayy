import type { ButtonHTMLAttributes, InputHTMLAttributes, ReactNode, TextareaHTMLAttributes } from 'react';
import { useId } from 'react';

type ButtonProps = ButtonHTMLAttributes<HTMLButtonElement> & { tone?: 'primary' | 'outline' | 'quiet' };

export function Button({ tone = 'primary', className = '', type = 'button', ...props }: ButtonProps) {
  const look = {
    primary: 'bg-amber px-5 py-3 font-semibold text-navy disabled:opacity-60',
    outline: 'border border-navy bg-card px-4 py-2.5 font-semibold text-navy disabled:opacity-60',
    quiet: 'px-3 py-2 text-muted hover:text-navy',
  }[tone];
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

type TextAreaProps = TextareaHTMLAttributes<HTMLTextAreaElement> & { label: string; error?: ReactNode };

export function TextArea({ label, error, ...props }: TextAreaProps) {
  const id = useId();
  return (
    <div>
      <label htmlFor={id} className="block font-medium text-sm">
        {label}
      </label>
      <textarea
        id={id}
        aria-invalid={error ? true : undefined}
        className="mt-1 w-full rounded-control border border-line bg-card px-4 py-3 text-navy outline-none focus:border-amber"
        {...props}
      />
      {error ? <p className="mt-1 text-red-700 text-sm">{error}</p> : null}
    </div>
  );
}

/** Yes or no, with its words. */
export function Checkbox({ label, ...props }: InputHTMLAttributes<HTMLInputElement> & { label: string }) {
  return (
    <label className="flex cursor-pointer items-center gap-2 rounded-control border border-line px-4 py-3 text-sm">
      <input type="checkbox" className="size-4 accent-navy" {...props} />
      {label}
    </label>
  );
}

/** A list to choose from. The label is read aloud; [shown] writes it above, as in a form. */
export function Select({
  label,
  shown = false,
  error,
  onChange,
  children,
  value,
}: {
  label: string;
  shown?: boolean;
  error?: ReactNode;
  value: string;
  onChange: (value: string) => void;
  children: ReactNode;
}) {
  const id = useId();
  return (
    <div>
      <label htmlFor={id} className={shown ? 'block font-medium text-sm' : 'sr-only'}>
        {label}
      </label>
      <select
        id={id}
        value={value}
        aria-invalid={error ? true : undefined}
        onChange={(event) => onChange(event.target.value)}
        className={`rounded-control border border-line bg-card text-navy outline-none focus:border-navy ${
          shown ? 'mt-1 w-full px-4 py-3' : 'px-3 py-2 text-sm'
        }`}
      >
        {children}
      </select>
      {error ? <p className="mt-1 text-red-700 text-sm">{error}</p> : null}
    </div>
  );
}

/** Why the API refused, under a form. */
export function RefusalText({ refusal }: { refusal?: { message: string; traceId?: string } }) {
  if (!refusal) return null;
  return (
    <div role="alert" className="mt-4 text-red-700 text-sm">
      <p>{refusal.message}</p>
      {refusal.traceId ? <p className="mt-1 text-muted text-xs">{refusal.traceId}</p> : null}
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
