import { LandingPage, landingMetadata } from "@/features/landing/landing-page";

// Built from the API on request (it is not reachable while the image builds).
export const dynamic = "force-dynamic";

export const generateMetadata = landingMetadata("category");

export default LandingPage({ kind: "category" });
