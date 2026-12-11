"use client";

import { useEffect, useState } from "react";

/**
 * A heading that types itself in, letter by letter, like a reply streaming in. Screen readers and
 * search engines get the whole text at once; the full text also holds the space, so nothing below
 * moves while it types. People who ask for less motion see it whole.
 */
export function TypedHeading({ text, className }: { text: string; className?: string }) {
  const [shown, setShown] = useState(0);

  // Types once per mount; give it a new key to type a new text.
  useEffect(() => {
    const still = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
    let i = still ? text.length - 1 : 0;
    const id = window.setInterval(() => {
      i += 1;
      setShown(i);
      if (i >= text.length) window.clearInterval(id);
    }, 45);
    return () => window.clearInterval(id);
  }, [text]);

  const typing = shown < text.length;
  return (
    <h1 className={className}>
      <span className="sr-only">{text}</span>
      <span aria-hidden className="relative block">
        <span className="invisible">{text}</span>
        <span className="absolute inset-0">
          {text.slice(0, shown)}
          {typing && (
            <span className="ms-0.5 inline-block h-[0.9em] w-[0.08em] translate-y-[0.1em] animate-pulse bg-accent" />
          )}
        </span>
      </span>
    </h1>
  );
}
