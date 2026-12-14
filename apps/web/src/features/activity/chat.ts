import type { Schemas } from "@crispai/api-client";

export type ActivityItem = Schemas["ActivityItem"];

/** Days and times in the chat are Israel's, where the people using the site are. */
export const CHAT_TIME_ZONE = "Asia/Jerusalem";

const dayFormat = new Intl.DateTimeFormat("en-CA", {
  timeZone: CHAT_TIME_ZONE,
  year: "numeric",
  month: "2-digit",
  day: "2-digit",
});

/** The calendar day of a moment in Israel, as "2026-12-14". */
export function dayKey(at: Date): string {
  return dayFormat.format(at);
}

export type ChatRow =
  | { type: "day"; key: string; at: Date }
  | {
      type: "message";
      item: ActivityItem;
      /** Posted by the person looking at the chat: their bubble sits on the other side. */
      own: boolean;
      /** Opens a run of messages from one person: it carries the name, avatar and tail. */
      first: boolean;
      /** Closes a run: more space follows it. */
      last: boolean;
    };

/**
 * Lays the feed out like a group chat: oldest first, a divider at each new day, and messages
 * from the same person in a row grouped under one name. The API sends the newest first.
 * Anonymous posts never group, since two of them may be two different people.
 */
export function chatRows(newestFirst: ActivityItem[], viewerId: string | null): ChatRow[] {
  const items = [...newestFirst].reverse();
  const rows: ChatRow[] = [];
  let lastDay: string | null = null;
  items.forEach((item, i) => {
    const at = new Date(item.created_at);
    const day = dayKey(at);
    if (day !== lastDay) {
      rows.push({ type: "day", key: day, at });
      lastDay = day;
    }
    const prev = items[i - 1];
    const next = items[i + 1];
    rows.push({
      type: "message",
      item,
      own: viewerId !== null && item.actor?.id === viewerId,
      first: !prev || !sameRun(prev, item),
      last: !next || !sameRun(item, next),
    });
  });
  return rows;
}

function sameRun(a: ActivityItem, b: ActivityItem): boolean {
  return (
    a.actor !== null &&
    a.actor.id === b.actor?.id &&
    dayKey(new Date(a.created_at)) === dayKey(new Date(b.created_at))
  );
}

/**
 * Name colours, like a group chat's: each person keeps one. Every pair reads at 4.5:1 or more on
 * the bubble, the first on white and the second on the dark bubble.
 */
const NAME_COLORS: [string, string][] = [
  ["#b5381f", "#f4a48c"],
  ["#0f766e", "#5eead4"],
  ["#4f46e5", "#a5b4fc"],
  ["#a21caf", "#f0abfc"],
  ["#4d7c0f", "#bef264"],
  ["#a16207", "#fcd34d"],
  ["#0369a1", "#7dd3fc"],
  ["#be123c", "#fda4af"],
];

/** The CSS colour of a person's name, the same for them everywhere. */
export function nameColor(id: string): string {
  let hash = 0;
  for (const ch of id) hash = (hash * 31 + ch.charCodeAt(0)) | 0;
  const [light, dark] = NAME_COLORS[Math.abs(hash) % NAME_COLORS.length]!;
  return `light-dark(${light}, ${dark})`;
}
