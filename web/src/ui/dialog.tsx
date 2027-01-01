import { type ReactNode, useEffect, useId, useRef } from 'react';

/** A question over the page. Escape and a click outside close it; the focus goes in, and back where it was. */
export function Dialog({
  title,
  onClose,
  children,
}: {
  title: string;
  onClose: () => void;
  children: ReactNode;
}) {
  const id = useId();
  const box = useRef<HTMLDivElement>(null);
  const close = useRef(onClose);
  close.current = onClose;

  useEffect(() => {
    const before = document.activeElement as HTMLElement | null;
    box.current?.focus();
    const onKey = (event: KeyboardEvent) => {
      if (event.key !== 'Escape') return;
      event.stopPropagation(); // the panel behind stays open
      close.current();
    };
    document.addEventListener('keydown', onKey, true);
    return () => {
      document.removeEventListener('keydown', onKey, true);
      before?.focus();
    };
  }, []);

  return (
    <div className="fixed inset-0 z-20 grid place-items-center overflow-y-auto p-4">
      <button
        type="button"
        tabIndex={-1}
        aria-hidden="true"
        className="fixed inset-0 cursor-default bg-navy/50"
        onClick={onClose}
      />
      <div
        ref={box}
        role="dialog"
        aria-modal="true"
        aria-labelledby={id}
        tabIndex={-1}
        className="relative w-full max-w-md rounded-card border border-line bg-card p-6 outline-none"
      >
        <h2 id={id} className="font-semibold text-lg">
          {title}
        </h2>
        {children}
      </div>
    </div>
  );
}
