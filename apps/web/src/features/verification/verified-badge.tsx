import type { Schemas } from "@crispai/api-client";
import { useTranslations } from "next-intl";

import { RosetteCheckIcon } from "@/components/icons";
import { cn } from "@/lib/utils";

export type VerificationKind = NonNullable<Schemas["UserSummary"]["verification_kind"]>;

/** The badge kind of a user, for responses from before `verification_kind` existed too. */
export function badgeOf(user: {
  verification_kind?: VerificationKind | null;
  is_verified_creator: boolean;
}): VerificationKind | null {
  return user.verification_kind ?? (user.is_verified_creator ? "creator" : null);
}

/** The rosette next to a verified name. Screen readers hear which badge it is. */
export function VerifiedBadge({
  kind,
  size = 22,
  className,
}: {
  kind: VerificationKind | null;
  size?: number;
  className?: string;
}) {
  const t = useTranslations("verification");
  if (!kind) return null;
  return (
    <RosetteCheckIcon
      size={size}
      className={cn("shrink-0 text-accent", className)}
      aria-hidden={false}
      role="img"
      aria-label={t(kind)}
    />
  );
}
