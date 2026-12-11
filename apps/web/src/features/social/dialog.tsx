"use client";

import { type ReactNode, useEffect, useRef } from "react";

/** Native <dialog> shown modally: focus trap, Escape and backdrop come from the browser. */
export function Dialog({
  title,
  onClose,
  children,
}: {
  title: string;
  onClose: () => void;
  children: ReactNode;
}) {
  const ref = useRef<HTMLDialogElement>(null);
  useEffect(() => {
    const dialog = ref.current;
    if (dialog && !dialog.open) dialog.showModal();
  }, []);
  return (
    <dialog
      ref={ref}
      aria-labelledby="dialog-title"
      onClose={onClose}
      className="m-auto w-[min(32rem,calc(100vw-2rem))] rounded-card border border-line bg-surface p-0 text-ink backdrop:bg-black/40"
      dir="rtl"
      lang="he"
    >
      <div className="flex flex-col gap-4 p-5">
        <h2 id="dialog-title" className="text-xl font-medium">
          {title}
        </h2>
        {children}
      </div>
    </dialog>
  );
}
