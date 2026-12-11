import { renderHook } from "@testing-library/react";
import { NextIntlClientProvider } from "next-intl";
import type { ReactNode } from "react";

import messages from "../../messages/he.json";

import { useDuration } from "./use-duration";

const wrapper = ({ children }: { children: ReactNode }) => (
  <NextIntlClientProvider locale="he" messages={messages}>
    {children}
  </NextIntlClientProvider>
);

it("never shows more than 59 minutes as minutes", () => {
  const { result } = renderHook(() => useDuration(), { wrapper });
  const { minutes, seconds } = result.current;
  expect(minutes(1)).toBe("דקה");
  expect(minutes(45)).toBe("45 דק׳");
  expect(minutes(60)).toBe("שעה");
  expect(minutes(90)).toBe("שעה ו-30 דק׳");
  expect(minutes(120)).toBe("שעתיים");
  expect(minutes(135)).toBe("שעתיים ו-15 דק׳");
  expect(minutes(195)).toBe("3 ש׳ ו-15 דק׳");
  expect(seconds(30)).toBe("30 שנ׳");
  expect(seconds(5400)).toBe("שעה ו-30 דק׳");
});
