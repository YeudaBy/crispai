"use client";

import { usePathname } from "next/navigation";
import { type ReactNode, useState } from "react";

import { Button } from "@/components/ui/button";
import { Sheet, SheetContent, SheetHeader, SheetTitle, SheetTrigger } from "@/components/ui/sheet";

import { MenuIcon } from "./icons";

type Props = { label: string; title: ReactNode; children: ReactNode; footer?: ReactNode };

/**
 * Phone and tablet menu: a shadcn Sheet that slides in from the inline end. It closes on Escape,
 * a tap outside, a followed link (even one to the current page) and any navigation, such as the
 * redirect after signing out. `footer` stays pinned to the bottom of the panel.
 */
export function MobileMenu(props: Props) {
  return <Menu key={usePathname()} {...props} />;
}

function Menu({ label, title, children, footer }: Props) {
  const [open, setOpen] = useState(false);
  return (
    <Sheet open={open} onOpenChange={setOpen}>
      <SheetTrigger asChild>
        <Button variant="ghost" size="icon" aria-label={label} className="rounded-full lg:hidden">
          <MenuIcon size={24} />
        </Button>
      </SheetTrigger>
      <SheetContent side="end" aria-describedby={undefined} className="gap-0 p-0">
        <SheetHeader className="border-b border-border">
          <SheetTitle>{title}</SheetTitle>
        </SheetHeader>
        <div
          className="flex flex-1 flex-col"
          onClickCapture={(e) => {
            if ((e.target as Element).closest("a")) setOpen(false);
          }}
        >
          <div className="flex-1 p-2">{children}</div>
          {footer && (
            <div className="sticky bottom-0 border-t border-border bg-card p-2 pb-[calc(0.5rem+env(safe-area-inset-bottom))]">
              {footer}
            </div>
          )}
        </div>
      </SheetContent>
    </Sheet>
  );
}
