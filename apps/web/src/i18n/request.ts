import { getRequestConfig } from "next-intl/server";

import { UI_LOCALE } from "@/lib/direction";

/**
 * The UI is Hebrew-only for now: no locale routing, no language switch. Strings still live
 * in messages/he.json (not hard-coded) so a later translation is cheap.
 */
export default getRequestConfig(async () => ({
  locale: UI_LOCALE,
  messages: (await import("../../messages/he.json")).default,
}));
