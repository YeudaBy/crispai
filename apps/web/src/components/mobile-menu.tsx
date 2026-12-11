"use client";

import { usePathname } from "next/navigation";
import { type ReactNode, useState } from "react";

import { Button } from "@/components/ui/button";
import { Sheet, SheetContent, SheetHeader, SheetTitle, SheetTrigger } from "@/components/ui/sheet";

import { MenuIcon } from "./icons";

type Props = { label: string; title: ReactNode; children: ReactNode };

/**
 * Phone and tablet menu: a shadcn Sheet that slides in from the inline end. It closes on Escape,
 * a tap outside, a followed link (even one to the current page) and any navigation, such as the
 * redirect after signing out.
 */
export function MobileMenu(props: Props) {
  return <Menu key={usePathname()} {...props} />;
}

function Menu({ label, title, children }: Props) {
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
          className="p-2"
          onClickCapture={(e) => {
            if ((e.target as Element).closest("a")) setOpen(false);
          }}
        >
          {children}
        </div>
      </SheetContent>
    </Sheet>
  );
}
