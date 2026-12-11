"use client";

import {
  type KeyboardEvent,
  type PointerEvent,
  type WheelEvent,
  useEffect,
  useRef,
  useState,
} from "react";
import { useTranslations } from "next-intl";

import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { Slider } from "@/components/ui/slider";
import {
  clampOffset,
  cropRect,
  MAX_ZOOM,
  MIN_ZOOM,
  type Offset,
  type Size,
  coverScale,
  zoomAround,
} from "@/lib/crop";
import { cn } from "@/lib/utils";

export type CropShape = "circle" | "wide" | "photo";

/** Output size in pixels: a square for a profile photo, 3:1 for a banner, 4:3 for a recipe. */
const OUTPUT: Record<CropShape, Size> = {
  circle: { width: 640, height: 640 },
  wide: { width: 1800, height: 600 },
  photo: { width: 1600, height: 1200 },
};

const FRAME: Record<CropShape, string> = {
  circle: "aspect-square max-w-80",
  wide: "aspect-[3/1]",
  photo: "aspect-[4/3] max-w-lg",
};

/**
 * Crop a photo before it is uploaded: drag (or use the arrow keys) to position it, and pinch,
 * scroll or use the slider to zoom. A circle crops a profile photo, `wide` a 3:1 banner, `photo` a
 * 4:3 recipe photo. Returns
 * a JPEG of the framed part.
 */
export function ImageCropper({
  src,
  shape,
  title,
  onCancel,
  onDone,
}: {
  /** An object URL of the picked photo; null closes the cropper. */
  src: string | null;
  shape: CropShape;
  title: string;
  onCancel: () => void;
  onDone: (cropped: File) => void;
}) {
  return (
    <Dialog open={src !== null} onOpenChange={(open) => !open && onCancel()}>
      <DialogContent className="max-w-xl">
        {src && <Cropper key={src} {...{ src, shape, title, onCancel, onDone }} />}
      </DialogContent>
    </Dialog>
  );
}

function Cropper({
  src,
  shape,
  title,
  onCancel,
  onDone,
}: {
  src: string;
  shape: CropShape;
  title: string;
  onCancel: () => void;
  onDone: (cropped: File) => void;
}) {
  const t = useTranslations("cropper");
  const [image, setImage] = useState<Size | null>(null);
  const [frame, setFrame] = useState<Size>({ width: 0, height: 0 });
  const [view, setView] = useState<{ zoom: number; offset: Offset }>({
    zoom: 1,
    offset: { x: 0, y: 0 },
  });
  const [busy, setBusy] = useState(false);
  const [failed, setFailed] = useState(false);
  const frameRef = useRef<HTMLDivElement>(null);
  const imgRef = useRef<HTMLImageElement>(null);
  const pointers = useRef(new Map<number, Offset>());
  const gesture = useRef<{ spread: number; zoom: number } | null>(null);

  useEffect(() => {
    const el = frameRef.current;
    if (!el) return;
    const measure = () => setFrame({ width: el.clientWidth, height: el.clientHeight });
    measure();
    if (typeof ResizeObserver === "undefined") return;
    const observer = new ResizeObserver(measure);
    observer.observe(el);
    return () => observer.disconnect();
  }, []);

  const ready = image !== null && frame.width > 0;
  const scale = ready ? coverScale(image, frame, view.zoom) : 0;

  function move(dx: number, dy: number) {
    if (!ready) return;
    setView((v) => ({
      ...v,
      offset: clampOffset(image, frame, v.zoom, { x: v.offset.x + dx, y: v.offset.y + dy }),
    }));
  }

  function zoomTo(zoom: number, focus?: Offset) {
    if (!ready) return;
    setView((v) => zoomAround(image, frame, v, zoom, focus));
  }

  /** A point in frame pixels from the frame's center. */
  function fromCenter(e: { clientX: number; clientY: number }): Offset {
    const box = frameRef.current!.getBoundingClientRect();
    return { x: e.clientX - box.left - box.width / 2, y: e.clientY - box.top - box.height / 2 };
  }

  function onPointerDown(e: PointerEvent<HTMLDivElement>) {
    e.currentTarget.setPointerCapture?.(e.pointerId);
    pointers.current.set(e.pointerId, { x: e.clientX, y: e.clientY });
    if (pointers.current.size === 2) {
      const [a, b] = [...pointers.current.values()];
      gesture.current = { spread: Math.hypot(a!.x - b!.x, a!.y - b!.y), zoom: view.zoom };
    }
  }

  function onPointerMove(e: PointerEvent<HTMLDivElement>) {
    const last = pointers.current.get(e.pointerId);
    if (!last) return;
    const now = { x: e.clientX, y: e.clientY };
    pointers.current.set(e.pointerId, now);
    if (pointers.current.size === 1) {
      move(now.x - last.x, now.y - last.y);
    } else if (gesture.current && pointers.current.size === 2) {
      const [a, b] = [...pointers.current.values()];
      const spread = Math.hypot(a!.x - b!.x, a!.y - b!.y);
      const middle = { clientX: (a!.x + b!.x) / 2, clientY: (a!.y + b!.y) / 2 };
      zoomTo((gesture.current.zoom * spread) / (gesture.current.spread || 1), fromCenter(middle));
    }
  }

  function onPointerUp(e: PointerEvent<HTMLDivElement>) {
    pointers.current.delete(e.pointerId);
    if (pointers.current.size < 2) gesture.current = null;
  }

  function onWheel(e: WheelEvent<HTMLDivElement>) {
    zoomTo(view.zoom * (e.deltaY < 0 ? 1.1 : 1 / 1.1), fromCenter(e));
  }

  function onKeyDown(e: KeyboardEvent<HTMLDivElement>) {
    const step = e.shiftKey ? 40 : 10;
    const moves: Record<string, [number, number]> = {
      ArrowLeft: [-step, 0],
      ArrowRight: [step, 0],
      ArrowUp: [0, -step],
      ArrowDown: [0, step],
    };
    const delta = moves[e.key];
    if (delta) move(...delta);
    else if (e.key === "+" || e.key === "=") zoomTo(view.zoom + 0.25);
    else if (e.key === "-") zoomTo(view.zoom - 0.25);
    else return;
    e.preventDefault();
  }

  async function save() {
    const img = imgRef.current;
    if (!ready || !img) return;
    setBusy(true);
    setFailed(false);
    try {
      const rect = cropRect(image, frame, view.zoom, view.offset);
      const out = OUTPUT[shape];
      // Never enlarge a small photo past its own pixels.
      const factor = Math.min(1, rect.width / out.width);
      const canvas = document.createElement("canvas");
      canvas.width = Math.max(1, Math.round(out.width * factor));
      canvas.height = Math.max(1, Math.round(out.height * factor));
      const context = canvas.getContext("2d");
      if (!context) throw new Error("no canvas");
      context.imageSmoothingQuality = "high";
      context.drawImage(
        img,
        rect.x,
        rect.y,
        rect.width,
        rect.height,
        0,
        0,
        canvas.width,
        canvas.height,
      );
      const blob = await new Promise<Blob | null>((resolve) =>
        canvas.toBlob(resolve, "image/jpeg", 0.9),
      );
      if (!blob) throw new Error("no image");
      onDone(new File([blob], `${shape}.jpg`, { type: "image/jpeg" }));
    } catch {
      setFailed(true);
      setBusy(false);
    }
  }

  return (
    <>
      <DialogHeader>
        <DialogTitle>{title}</DialogTitle>
        <DialogDescription>{t("hint")}</DialogDescription>
      </DialogHeader>
      <div
        ref={frameRef}
        tabIndex={0}
        role="group"
        aria-roledescription={t("frame")}
        aria-label={t("frameLabel")}
        onPointerDown={onPointerDown}
        onPointerMove={onPointerMove}
        onPointerUp={onPointerUp}
        onPointerCancel={onPointerUp}
        onWheel={onWheel}
        onKeyDown={onKeyDown}
        className={cn(
          "relative mx-auto w-full cursor-grab touch-none overflow-hidden bg-surface-2 outline-none select-none focus-visible:ring-4 focus-visible:ring-ring/40 active:cursor-grabbing",
          FRAME[shape],
          "rounded-card",
        )}
      >
        {/* eslint-disable-next-line @next/next/no-img-element -- a local file being cropped */}
        <img
          ref={imgRef}
          src={src}
          alt=""
          draggable={false}
          onLoad={(e) =>
            setImage({
              width: e.currentTarget.naturalWidth,
              height: e.currentTarget.naturalHeight,
            })
          }
          onError={() => setFailed(true)}
          className="pointer-events-none absolute max-w-none"
          style={
            ready
              ? {
                  width: image.width * scale,
                  height: image.height * scale,
                  left: (frame.width - image.width * scale) / 2 + view.offset.x,
                  top: (frame.height - image.height * scale) / 2 + view.offset.y,
                }
              : { opacity: 0 }
          }
        />
        {shape === "circle" && (
          // Dims what falls outside the round photo.
          <div
            aria-hidden
            className="pointer-events-none absolute inset-0 rounded-full shadow-[0_0_0_9999px_rgb(0_0_0/0.45)]"
          />
        )}
      </div>
      <Slider
        thumbLabel={t("zoom")}
        thumbValueText={`${Math.round(view.zoom * 100)}%`}
        min={MIN_ZOOM}
        max={MAX_ZOOM}
        step={0.01}
        value={[view.zoom]}
        onValueChange={([zoom]) => zoom !== undefined && zoomTo(zoom)}
        disabled={!ready}
      />
      {failed && (
        <p role="alert" className="text-sm text-danger">
          {t("failed")}
        </p>
      )}
      <DialogFooter>
        <Button variant="outline" onClick={onCancel} disabled={busy}>
          {t("cancel")}
        </Button>
        <Button onClick={save} disabled={!ready || busy}>
          {t("save")}
        </Button>
      </DialogFooter>
    </>
  );
}
