import { describe, expect, it } from "vitest";

import {
  deckReducer,
  dragDecision,
  dragProgress,
  EMPTY_DECK,
  keyAction,
  type SwipeCard,
  UNDO_LIMIT,
} from "./model";

function card(id: string): SwipeCard {
  return {
    recipe: { id, slug: id, title: id } as SwipeCard["recipe"],
    category: null,
    ingredients: [],
    ingredient_count: 0,
    step_count: 0,
    dietary_flags: [],
  };
}

describe("deckReducer", () => {
  it("adds only cards it hasn't shown and notices the end", () => {
    let s = deckReducer(EMPTY_DECK, { type: "loaded", cards: [card("a"), card("b")], asked: 2 });
    expect(s.cards.map((c) => c.recipe.id)).toEqual(["a", "b"]);
    expect(s.exhausted).toBe(false);
    s = deckReducer(s, { type: "loaded", cards: [card("b"), card("c")], asked: 20 });
    expect(s.cards.map((c) => c.recipe.id)).toEqual(["a", "b", "c"]);
    expect(s.seen).toEqual(["a", "b", "c"]);
    expect(s.exhausted).toBe(true);
  });

  it("saves, skips and undoes", () => {
    let s = deckReducer(EMPTY_DECK, {
      type: "loaded",
      cards: [card("a"), card("b"), card("c")],
      asked: 3,
    });
    s = deckReducer(s, { type: "decide", action: "save" });
    s = deckReducer(s, { type: "decide", action: "skip" });
    expect(s.cards.map((c) => c.recipe.id)).toEqual(["c"]);
    expect(s.saved.map((c) => c.recipe.id)).toEqual(["a"]);
    s = deckReducer(s, { type: "undo" });
    expect(s.cards.map((c) => c.recipe.id)).toEqual(["b", "c"]);
    s = deckReducer(s, { type: "undo" });
    expect(s.cards.map((c) => c.recipe.id)).toEqual(["a", "b", "c"]);
    expect(s.saved).toEqual([]);
    expect(deckReducer(s, { type: "undo" })).toBe(s);
  });

  it("keeps a limited undo history", () => {
    const cards = Array.from({ length: UNDO_LIMIT + 3 }, (_, i) => card(String(i)));
    let s = deckReducer(EMPTY_DECK, { type: "loaded", cards, asked: cards.length });
    for (let i = 0; i < cards.length; i++) s = deckReducer(s, { type: "decide", action: "skip" });
    expect(s.history).toHaveLength(UNDO_LIMIT);
    expect(deckReducer(s, { type: "decide", action: "save" })).toBe(s);
  });
});

describe("drag and keys", () => {
  it("decides past a third of the width, right saves", () => {
    expect(dragDecision(100, 300)).toBe("save");
    expect(dragDecision(-100, 300)).toBe("skip");
    expect(dragDecision(99, 300)).toBeNull();
    expect(dragProgress(50, 300)).toBeCloseTo(0.5);
    expect(dragProgress(-500, 300)).toBe(1);
  });

  it("maps keys", () => {
    expect(keyAction("ArrowRight")).toBe("save");
    expect(keyAction("ArrowLeft")).toBe("skip");
    expect(keyAction("z")).toBe("undo");
    expect(keyAction("Enter")).toBe("open");
    expect(keyAction(" ")).toBe("flip");
    expect(keyAction("a")).toBeNull();
  });
});
