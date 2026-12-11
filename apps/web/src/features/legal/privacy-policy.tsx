import { LegalDocument } from "./legal-document";

/** The privacy policy (linked from Google Play and the site footer). Text lives in `privacy.*`. */
export function PrivacyPolicy() {
  return <LegalDocument namespace="privacy" />;
}
