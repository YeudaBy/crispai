import "server-only";

import { accessToken, userApi } from "@/lib/session/server";

/** API client for Server Components, acting as the signed-in user when there is one. */
export async function serverApi() {
  return userApi(await accessToken());
}
