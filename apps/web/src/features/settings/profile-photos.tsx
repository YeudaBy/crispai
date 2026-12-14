"use client";

import type { Me } from "@crispai/api-client";
import { unwrap } from "@crispai/api-client";
import { useRouter } from "next/navigation";
import { useTranslations } from "next-intl";
import { useRef, useState } from "react";

import { type CropShape, ImageCropper } from "@/components/image-cropper";
import { EditIcon, TrashIcon } from "@/components/icons";
import { UserAvatar } from "@/components/user-avatar";
import { browserApi } from "@/lib/api/browser";
import { ACCEPTED_IMAGES, uploadImage } from "@/lib/upload";

type Slot = "avatar" | "banner";
const SHAPE: Record<Slot, CropShape> = { avatar: "circle", banner: "wide" };

/**
 * Your profile photo and the wide banner on your page. A picked photo opens the cropper; the
 * cropped image is uploaded and saved at once, without the form's save button.
 */
export function ProfilePhotos({ me }: { me: Me }) {
  const t = useTranslations("settings");
  const router = useRouter();
  const [avatarUrl, setAvatarUrl] = useState(me.avatar_url ?? null);
  const [bannerUrl, setBannerUrl] = useState(me.banner_url ?? null);
  const [picking, setPicking] = useState<{ slot: Slot; src: string } | null>(null);
  const [status, setStatus] = useState("");
  const [busy, setBusy] = useState<Slot | null>(null);
  const inputs = { avatar: useRef<HTMLInputElement>(null), banner: useRef<HTMLInputElement>(null) };

  async function save(slot: Slot, mediaId: string | null) {
    const me = unwrap(
      await browserApi.PATCH("/v1/me", {
        body: slot === "avatar" ? { avatar_media_id: mediaId } : { banner_media_id: mediaId },
      }),
    );
    setAvatarUrl(me.avatar_url ?? null);
    setBannerUrl(me.banner_url ?? null);
    // The photo shows next to the name on every page.
    router.refresh();
  }

  function closeCropper() {
    if (picking) URL.revokeObjectURL(picking.src);
    setPicking(null);
  }

  async function upload(slot: Slot, file: File) {
    closeCropper();
    setBusy(slot);
    try {
      const media = await uploadImage(file, (phase) => setStatus(t(`photo_${phase}`)));
      await save(slot, media.id);
      setStatus(t(slot === "avatar" ? "avatarSaved" : "bannerSaved"));
    } catch {
      setStatus(t("photoFailed"));
    } finally {
      setBusy(null);
    }
  }

  async function remove(slot: Slot) {
    setBusy(slot);
    try {
      await save(slot, null);
      setStatus(t(slot === "avatar" ? "avatarRemoved" : "bannerRemoved"));
    } catch {
      setStatus(t("photoFailed"));
    } finally {
      setBusy(null);
    }
  }

  const picker = (slot: Slot) => (
    <input
      ref={inputs[slot]}
      type="file"
      accept={ACCEPTED_IMAGES}
      className="sr-only"
      tabIndex={-1}
      aria-hidden
      onChange={(e) => {
        const file = e.target.files?.[0];
        e.target.value = "";
        if (file) setPicking({ slot, src: URL.createObjectURL(file) });
      }}
      data-testid={`${slot}-file`}
    />
  );

  // Small round edit and delete buttons that sit on the photo itself. Delete only when a photo
  // is set. Each says what it does to a screen reader and on hover.
  const iconButton =
    "pointer-events-auto flex size-11 items-center justify-center rounded-full border border-line bg-surface/90 shadow-md backdrop-blur-sm transition hover:bg-surface focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-focus disabled:opacity-60";
  const editButton = (slot: Slot, has: boolean) => {
    const label = t(has ? `${slot}Change` : `${slot}Upload`);
    return (
      <button
        type="button"
        aria-label={label}
        title={label}
        disabled={busy !== null}
        onClick={() => inputs[slot].current?.click()}
        className={`${iconButton} text-ink`}
      >
        {busy === slot ? (
          <span
            aria-hidden
            className="size-4 animate-spin rounded-full border-2 border-ink border-t-transparent"
          />
        ) : (
          <EditIcon size={18} aria-hidden />
        )}
      </button>
    );
  };
  const deleteButton = (slot: Slot) => (
    <button
      type="button"
      aria-label={t(`${slot}Remove`)}
      title={t(`${slot}Remove`)}
      disabled={busy !== null}
      onClick={() => remove(slot)}
      className={`${iconButton} text-danger`}
    >
      <TrashIcon size={18} aria-hidden />
    </button>
  );

  return (
    <section aria-labelledby="photos-label" className="flex flex-col gap-4">
      <h2 id="photos-label" className="font-medium">
        {t("photos")}
      </h2>
      <div className="flex flex-col gap-2">
        <div className="relative aspect-[3/1] overflow-hidden rounded-card bg-surface-2">
          {bannerUrl ? (
            // eslint-disable-next-line @next/next/no-img-element -- already resized by the API
            <img src={bannerUrl} alt={t("bannerAlt")} className="size-full object-cover" />
          ) : (
            <p className="flex size-full items-center justify-center p-4 text-center text-sm text-ink-muted">
              {t("bannerEmpty")}
            </p>
          )}
          <div className="pointer-events-none absolute end-2 bottom-2 flex gap-2">
            {bannerUrl !== null && deleteButton("banner")}
            {editButton("banner", bannerUrl !== null)}
          </div>
          {picker("banner")}
        </div>
      </div>
      <div className="flex items-center gap-4">
        <div className="relative shrink-0 p-2">
          <UserAvatar
            user={{ ...me, avatar_url: avatarUrl }}
            className="size-24 border border-line"
          />
          {avatarUrl !== null && (
            <div className="absolute end-0 top-0">{deleteButton("avatar")}</div>
          )}
          <div className="absolute end-0 bottom-0">{editButton("avatar", avatarUrl !== null)}</div>
          {picker("avatar")}
        </div>
        <p className="text-sm text-muted-foreground">{t("avatarPhotoHint")}</p>
      </div>
      <p role="status" aria-live="polite" className="min-h-5 text-sm text-ink-muted">
        {status}
      </p>
      <ImageCropper
        src={picking?.src ?? null}
        shape={SHAPE[picking?.slot ?? "avatar"]}
        title={t(picking?.slot === "banner" ? "cropBanner" : "cropAvatar")}
        onCancel={closeCropper}
        onDone={(cropped) => picking && upload(picking.slot, cropped)}
      />
    </section>
  );
}
