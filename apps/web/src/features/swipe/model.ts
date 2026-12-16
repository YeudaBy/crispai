import type { Schemas } from "@crispai/api-client";

export type SwipeCard = Schemas["SwipeCard"];
export type SwipeAction = "save" | "skip";

/** How many cards back "undo" can reach. */
export const UNDO_LIMIT = 10;
/** Ask the API for more when this few cards are left. */
export const REFILL_AT = 5;
/** Cards per request. */
export const BATCH = 20;
/** A drag past this share of the card's width decides it. */
export const DECIDE_SHARE = 1 / 3;

export interface DeckState {
  cards: SwipeCard[];
  /** Every recipe shown so far, so a refill never repeats one (and guests can exclude them). */
  seen: string[];
  history: { card: SwipeCard; action: SwipeAction }[];
  /** Saved in this session, newest last. */
  saved: SwipeCard[];
  /** The API has nothing more for these filters. */
  exhausted: boolean;
}

export type DeckEvent =
  | { type: "loaded"; cards: SwipeCard[]; asked: number }
  | { type: "decide"; action: SwipeAction }
  | { type: "undo" };

export const EMPTY_DECK: DeckState = {
  cards: [],
  seen: [],
  history: [],
  saved: [],
  exhausted: false,
};

export function deckReducer(state: DeckState, event: DeckEvent): DeckState {
  switch (event.type) {
    case "loaded": {
      const fresh = event.cards.filter((c) => !state.seen.includes(c.recipe.id));
      return {
        ...state,
        cards: [...state.cards, ...fresh],
        seen: [...state.seen, ...fresh.map((c) => c.recipe.id)],
        exhausted: event.cards.length < event.asked || fresh.length === 0,
      };
    }
    case "decide": {
      const [top, ...rest] = state.cards;
      if (!top) return state;
      return {
        ...state,
        cards: rest,
        history: [...state.history, { card: top, action: event.action }].slice(-UNDO_LIMIT),
        saved: event.action === "save" ? [...state.saved, top] : state.saved,
      };
    }
    case "undo": {
      const last = state.history.at(-1);
      if (!last) return state;
      return {
        ...state,
        cards: [last.card, ...state.cards],
        history: state.history.slice(0, -1),
        saved:
          last.action === "save"
            ? state.saved.filter((c) => c.recipe.id !== last.card.recipe.id)
            : state.saved,
      };
    }
  }
}

/** Which way a drag decides, or null while it is still under the threshold. */
export function dragDecision(dx: number, width: number): SwipeAction | null {
  if (width <= 0 || Math.abs(dx) < width * DECIDE_SHARE) return null;
  // Right always saves, also in a right-to-left page: the heart button sits on the right.
  return dx > 0 ? "save" : "skip";
}

/** 0 to 1: how far the drag is toward deciding, for the stamp's opacity. */
export function dragProgress(dx: number, width: number): number {
  if (width <= 0) return 0;
  return Math.min(1, Math.abs(dx) / (width * DECIDE_SHARE));
}

/** The keyboard shortcut for a key, if any. Arrows are physical: → saves, ← skips. */
export function keyAction(key: string): SwipeAction | "undo" | "open" | "flip" | null {
  switch (key) {
    case "ArrowRight":
      return "save";
    case "ArrowLeft":
      return "skip";
    case "ArrowUp":
    case "Enter":
      return "open";
    case " ":
      return "flip";
    case "z":
    case "Z":
    case "Backspace":
      return "undo";
    default:
      return null;
  }
}
