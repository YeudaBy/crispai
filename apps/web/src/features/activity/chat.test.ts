import { chatRows, dayKey, nameColor } from "./chat";

const person = (id: string) => ({
  id,
  handle: id,
  display_name: id,
  avatar_url: null,
  default_avatar: "whisk" as const,
  is_verified_creator: false,
});
const recipe = {
  id: "r1",
  slug: "cake",
  title: "Cake",
  language: "en",
  cover: null,
  author: person("x"),
};
const post = (id: string, actor: string | null, at: string) => ({
  id,
  kind: "cooked" as const,
  actor: actor ? person(actor) : null,
  recipe,
  photo: null,
  text: null,
  target_id: id,
  reactions: { counts: [] },
  created_at: at,
});

it("counts days in Israel's time", () => {
  // 23:30 UTC on the 13th is already the 14th in Israel.
  expect(dayKey(new Date("2026-12-13T23:30:00Z"))).toBe("2026-12-14");
});

it("lays posts out oldest first, with day dividers and runs per person", () => {
  const rows = chatRows(
    [
      post("5", null, "2026-12-14T09:00:00Z"),
      post("4", null, "2026-12-14T08:00:00Z"),
      post("3", "b", "2026-12-14T07:00:00Z"),
      post("2", "a", "2026-12-14T06:00:00Z"),
      post("1", "a", "2026-12-13T06:00:00Z"),
    ],
    "b",
  );
  expect(
    rows.map((r) =>
      r.type === "day"
        ? r.key
        : `${r.item.id}${r.first ? "^" : ""}${r.last ? "$" : ""}${r.own ? "*" : ""}`,
    ),
  ).toEqual(["2026-12-13", "1^$", "2026-12-14", "2^$", "3^$*", "4^$", "5^$"]);
});

it("groups consecutive posts from one person on one day", () => {
  const rows = chatRows(
    [
      post("3", "a", "2026-12-14T09:00:00Z"),
      post("2", "a", "2026-12-14T08:00:00Z"),
      post("1", "a", "2026-12-14T07:00:00Z"),
    ],
    null,
  );
  const marks = rows.flatMap((r) => (r.type === "message" ? [[r.first, r.last]] : []));
  expect(marks).toEqual([
    [true, false],
    [false, false],
    [false, true],
  ]);
});

it("gives each person one name colour", () => {
  expect(nameColor("user-1")).toBe(nameColor("user-1"));
  expect(nameColor("user-1")).toMatch(/^light-dark\(#[0-9a-f]{6}, #[0-9a-f]{6}\)$/);
});
