import { AVATAR_PATHS, type DefaultAvatarKey, VIEW_BOX } from "@/generated/default-avatars";
import { cn } from "@/lib/utils";

/**
 * How much bigger to draw the face than the body. The lines stay 1.25px at any size, so in a
 * 24-32px avatar the face as drawn is a few pixels across and reads as no face at all.
 */
const FACE_SCALE = { small: 1.7, medium: 1.25, large: 1 } as const;
export type FaceSize = keyof typeof FACE_SCALE;

/**
 * One of the default drawings: a kitchen thing in a chef hat. Lines stay thin at any size.
 * Pass `face="small"` below about 40px and `"medium"` up to about 64px.
 */
export function KitchenDrawing({
  avatar,
  face = "large",
  className,
}: {
  avatar: DefaultAvatarKey;
  face?: FaceSize;
  className?: string;
}) {
  const art = AVATAR_PATHS[avatar] ?? AVATAR_PATHS.pot;
  const k = FACE_SCALE[face];
  const [cx = 32, cy = 40] = art.face.center;
  return (
    <svg
      viewBox={`0 0 ${VIEW_BOX} ${VIEW_BOX}`}
      fill="none"
      strokeWidth={1.25}
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden
      focusable="false"
      className={cn("size-full", className)}
    >
      <g stroke="currentColor">
        {art.ink.map((d) => (
          <path key={d} d={d} vectorEffect="non-scaling-stroke" />
        ))}
      </g>
      <g className="text-accent" stroke="currentColor">
        {art.accent.map((d) => (
          <path key={d} d={d} vectorEffect="non-scaling-stroke" />
        ))}
      </g>
      <g fill="currentColor" stroke="none">
        {art.dots.map((d) => (
          <path key={d} d={d} />
        ))}
      </g>
      <g
        data-part="face"
        transform={
          k === 1 ? undefined : `translate(${cx} ${cy}) scale(${k}) translate(${-cx} ${-cy})`
        }
        stroke="currentColor"
        strokeWidth={k > 1 ? 1.5 : 1.25}
      >
        {art.face.strokes.map((d) => (
          <path key={d} d={d} vectorEffect="non-scaling-stroke" />
        ))}
        {/* A thin outline keeps each eye at least about 1.5px wide however small the avatar. */}
        <g fill="currentColor" strokeWidth={1}>
          {art.face.eyes.map((d) => (
            <path key={d} d={d} vectorEffect="non-scaling-stroke" />
          ))}
        </g>
      </g>
    </svg>
  );
}
