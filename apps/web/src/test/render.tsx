import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { render } from "@testing-library/react";
import { NextIntlClientProvider } from "next-intl";
import type { ReactElement } from "react";

import { ConfirmProvider } from "@/components/confirm";
import { Toaster } from "@/components/ui/sonner";

import messages from "../../messages/he.json";

export function renderWithProviders(ui: ReactElement) {
  const client = new QueryClient({ defaultOptions: { queries: { retry: false } } });
  return render(
    <NextIntlClientProvider locale="he" messages={messages} timeZone="Asia/Jerusalem">
      <QueryClientProvider client={client}>
        <ConfirmProvider>{ui}</ConfirmProvider>
        <Toaster />
      </QueryClientProvider>
    </NextIntlClientProvider>,
  );
}
