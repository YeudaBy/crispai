import { SteamLoader } from "@/components/steam-loader";

/** Shown while a page's data loads. Lists inside a page keep their own skeletons. */
export default function Loading() {
  return (
    <div className="flex min-h-[50vh] items-center justify-center">
      <SteamLoader size="lg" showLabel />
    </div>
  );
}
