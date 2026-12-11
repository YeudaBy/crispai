import { cn } from "@/lib/utils";

/** A round avatar: the photo when there is one, otherwise the first letter of the name. */
export function UserAvatar({
  name,
  url,
  className,
}: {
  name: string;
  url?: string | null | undefined;
  className?: string;
}) {
  return (
    <div
      aria-hidden
      className={cn(
        "flex size-24 shrink-0 items-center justify-center overflow-hidden rounded-full bg-accent-soft text-3xl font-medium text-accent",
        className,
      )}
    >
      {url ? (
        // eslint-disable-next-line @next/next/no-img-element -- small avatar, already resized
        <img src={url} alt="" className="size-full object-cover" />
      ) : (
        name.slice(0, 1)
      )}
    </div>
  );
}
