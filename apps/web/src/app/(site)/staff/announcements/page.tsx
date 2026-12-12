import { unwrap } from "@crispai/api-client";
import type { Metadata } from "next";
import { notFound, redirect } from "next/navigation";
import { getFormatter, getTranslations } from "next-intl/server";

import { sendAnnouncement } from "@/features/staff/announcement-actions";
import { AnnouncementForm } from "@/features/staff/announcement-form";
import { needsStepUp } from "@/features/staff/form-state";
import { staffGate, stepFor } from "@/features/staff/gate";
import { StaffNav } from "@/features/staff/staff-nav";
import { accessToken, userApi } from "@/lib/session/server";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("staff.announcements");
  return { title: t("title"), robots: { index: false } };
}

const card = "flex flex-col gap-4 rounded-card border border-line bg-surface p-6";

/** Team announcements (admins and up): write one, see who it reaches, and what went out. */
export default async function AnnouncementsPage() {
  const { viewer, mfa } = await staffGate("/staff/announcements");
  if (viewer.role !== "admin" && viewer.role !== "super_admin") notFound();
  const step = stepFor(mfa);
  if (step) redirect(step);

  const api = userApi(await accessToken());
  let audience, history;
  try {
    [audience, history] = await Promise.all([
      api.GET("/v1/admin/announcements/audience").then(unwrap),
      api.GET("/v1/admin/announcements").then(unwrap),
    ]);
  } catch (error) {
    if (needsStepUp(error)) redirect("/staff/verify");
    throw error;
  }
  const t = await getTranslations("staff.announcements");
  const format = await getFormatter();

  return (
    <div className="mx-auto flex max-w-3xl flex-col gap-6">
      <div className="flex flex-col gap-1">
        <h1 className="text-2xl font-medium">{t("title")}</h1>
        <p className="text-ink-muted">{t("intro")}</p>
      </div>
      <StaffNav role={viewer.role} current="announcements" />

      <section aria-labelledby="announcement-compose" className={card}>
        <h2 id="announcement-compose" className="text-lg font-medium">
          {t("compose")}
        </h2>
        <AnnouncementForm audience={audience} action={sendAnnouncement} />
      </section>

      <section aria-labelledby="announcement-history" className="flex flex-col gap-3">
        <h2 id="announcement-history" className="text-lg font-medium">
          {t("history")}
        </h2>
        {history.items.length === 0 ? (
          <p className="rounded-card border border-dashed border-line p-8 text-center text-ink-muted">
            {t("empty")}
          </p>
        ) : (
          <ul className="flex flex-col gap-3">
            {history.items.map((item) => (
              <li key={item.id} className={card}>
                <div className="flex flex-wrap items-baseline justify-between gap-2">
                  <p className="font-medium" dir="auto">
                    {item.title}
                    {item.only_me && (
                      <span className="ms-2 rounded-full bg-surface-2 px-2 py-0.5 text-xs font-normal text-ink-muted">
                        {t("testBadge")}
                      </span>
                    )}
                  </p>
                  <time dateTime={item.created_at} className="text-sm text-ink-muted">
                    {format.dateTime(new Date(item.created_at), {
                      dateStyle: "medium",
                      timeStyle: "short",
                    })}
                  </time>
                </div>
                <p className="whitespace-pre-line text-sm" dir="auto">
                  {item.body}
                </p>
                <p className="text-sm text-ink-muted">
                  {(["in_app", "push", "email"] as const)
                    .filter((channel) => item.channels[channel])
                    .map((channel) => t(`channels.${channel}`))
                    .join(" · ")}
                  {" · "}
                  {item.sent_at ? t("sentTo", { count: item.recipients }) : t("sending")}
                </p>
              </li>
            ))}
          </ul>
        )}
      </section>
    </div>
  );
}
