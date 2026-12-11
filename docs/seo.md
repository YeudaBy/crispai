# Search and AI discoverability

How CrispAI pages are found in Google and cited by AI answer engines (ChatGPT search,
Perplexity, Claude, Gemini, Google AI Overviews), and what the code does about it.
Sources were read in December 2026; re-check them when something here looks off.

## What the engines document

**Documented by the vendor**

- **Google recipe rich results** ([Recipe structured data](https://developers.google.com/search/docs/data-types/recipe)):
  `name` and `image` are required. Recommended: `author`, `datePublished`, `description`,
  `prepTime`/`cookTime`/`totalTime` (ISO 8601), `recipeYield` (servings as a plain number),
  `recipeIngredient`, `recipeInstructions` as `HowToStep` (or `HowToSection` when a recipe has
  named parts), `recipeCategory`, `recipeCuisine`, `keywords`, `nutrition.calories`,
  `aggregateRating`, `video`. Images: several, at least 50,000 pixels (width × height), ideally
  16:9, 4:3 and 1:1. Step text holds only the instruction, no "Step 1".
- **Google AI Overviews / AI Mode** ([AI features and your website](https://developers.google.com/search/docs/appearance/ai-features)):
  no special markup or file. A page must be indexed and eligible for a snippet. Google says
  structured data is not required for these features and that it does not use llms.txt.
- **Google-Extended** ([overview](https://developers.google.com/crawling/docs/google-extended)):
  controls training of Google's models and grounding in Google products outside Search. It
  does not affect Search or AI Overviews.
- **OpenAI** ([crawlers](https://developers.openai.com/api/docs/bots)): `OAI-SearchBot` decides
  whether a site appears in ChatGPT search answers; `GPTBot` is for training only;
  `ChatGPT-User` fetches a page when a user asks, and robots.txt may not apply to it.
- **Perplexity** ([crawlers](https://docs.perplexity.ai/docs/resources/perplexity-crawlers.md)):
  `PerplexityBot` for search results (not training), `Perplexity-User` for user-requested
  fetches.
- **Anthropic** ([robots.txt controls](https://support.claude.com/en/articles/8896518)):
  `ClaudeBot` for training, `Claude-SearchBot` for search, `Claude-User` for user requests.
- **Google Search features for a site like ours** ([search gallery](https://developers.google.com/structured-data/gallery/)):
  Recipe (single result and host carousel), ProfilePage, Breadcrumb, Organization.

**Not documented (our reading, treat as a guess)**

- AI answer engines seem to favour pages whose main content is in the server HTML, with
  clear headings and lists, and they appear to read schema.org data when it is there. None of
  them publishes a ranking recipe.
- llms.txt ([llmstxt.org](https://llmstxt.org/)): no major engine says it reads it, and Google
  says it doesn't. Assistants that fetch pages for a user (and coding agents) do pick it up, and
  it costs little, so we ship one as a map of the site (owner's go-ahead, 2026-12-11).
- The docs above don't say whether recipe rich results show for Hebrew pages. Google gives no
  language list for them, so we assume they can.

## What the site does

| Where | What |
|---|---|
| Recipe page `/r/{id}-{slug}` | `Recipe` + `BreadcrumbList` JSON-LD (Home > first category > recipe, or the author when there is no category) (`features/recipe/jsonld.ts`), canonical URL, Open Graph `article` and Twitter `summary_large_image` with a 1200 × 630 card (title over the cover, or a branded card without a photo), `noindex` unless the recipe is public and published |
| Profile `/@handle` | `ProfilePage` JSON-LD with the person, links as `sameAs`; canonical; Open Graph `profile`; `noindex` while the profile has no public recipes |
| Home | `WebSite` (with a `SearchAction` for `/search?q=`) + `Organization` JSON-LD, its own title and description; category chips link to the browse pages |
| Browse pages `/recipes`, `/recipes/{category}`, `/cuisines/{cuisine}`, `/diets/{flag}` (`features/landing/`) | For searches like "מתכונים למאפים" or "מתכונים טבעוניים". Own title and intro per item in `he.json` (`landing.*`, with a template for items added later), `CollectionPage` + `ItemList` + `BreadcrumbList` JSON-LD, links to sibling pages. `noindex, follow` and left out of the sitemap until a page lists 3 public recipes. URL slugs use hyphens (`gluten-free`); the footer links to the hub |
| Every page | `og:site_name`, `og:locale he_IL`, the fallback card `public/og-default.png` (built by `docs/brand/build_og.py`) |
| Signed-in screens, search, editor, cooking mode | `noindex`; most are also listed under `Disallow` in robots.txt |
| `/robots.txt` (`app/robots.ts`) | allows everything public, blocks `/api/`, `/v1/` and signed-in screens, lists the sitemap |
| `/sitemap.xml` (`app/sitemap.ts`) | static pages, browse pages with at least 3 recipes, every public recipe from the discover feed (with `lastmod` and cover image), and their authors' profiles. Up to 10,000 recipes; split with `generateSitemaps` before that |
| `/llms.txt` (`app/llms.txt/route.ts`, `lib/llms.ts`) | Markdown map of the site for AI assistants (llmstxt.org): what CrispAI is, the URL patterns, how to search, the browse pages with at least 3 recipes, the 50 newest public recipes, and a request to credit and link the author. Links only, no recipe text, so it is no bulk copy of the recipes; we don't ship `llms-full.txt` for the same reason. 404 when `SEARCH_INDEXING=off`. Shares its API reads with the sitemap (`lib/catalog.ts`) |

Recipe images (`features/recipe/share-image.ts`): the API draws them once per title and cover
(`GET /v1/recipes/{id}/share-image/{card|16x9|4x3|1x1}`, Pillow, Heebo, cached in media storage
under `share/`) and the web serves them at `/r/{id}-{slug}/images/{variant}.jpg?v={version}`. Only
published recipes that are public or unlisted have them; private ones keep the plain cover. The
JSON-LD lists the 16:9, 4:3 and 1:1 crops first, because Google asks for those ratios. The
endpoint is left out of the OpenAPI schema: only the web route uses it and it returns bytes.

Recipes without any photo can't get a recipe rich result (Google requires `image`). We never
fill it with the site logo, because the image has to show the dish.

## Hosts

With `LANDING_HOST` set (infra/deploy/README.md "Hosts"), the page about the project is the
landing host's root and its canonical URL; `/about` on any host redirects there (308), and the
app's sitemap leaves `/about` out. The landing host has its own `robots.txt` and a one-page
`sitemap.xml`. Every other path on it redirects to the same path in the app, so links shared
before the split keep their place. Hosts in `SITE_ALIASES` (staging) send `X-Robots-Tag: noindex`
and a `robots.txt` that disallows everything.

## Crawler policy

- Allowed: Googlebot, Bingbot and every search or answer crawler that links back
  (OAI-SearchBot, ChatGPT-User, PerplexityBot, Perplexity-User, Claude-SearchBot, Claude-User),
  plus Google-Extended so Gemini can ground answers on our pages.
- Blocked by default: crawlers that only collect training data (GPTBot, ClaudeBot,
  Applebot-Extended, CCBot, meta-externalagent). The recipes belong to the people who wrote
  them. The site owner confirmed this choice on 2026-12-11. Changing it is one list in
  `lib/seo.ts` (`TRAINING_CRAWLERS`), and only with the owner's yes.
- `SEARCH_INDEXING=off` makes robots.txt block everything and every page say `noindex`. Use it
  on any server that is not the public site.

## Operations checklist

Things only the site owner can do (they need their Google or Microsoft account):

1. Verify the production domain in Google Search Console (a DNS TXT record), then submit
   `https://<domain>/sitemap.xml`.
2. In Search Console, watch the "Recipes" enhancement report and fix what it flags.
3. Add the site to Bing Webmaster Tools (it can import from Search Console). Bing's index also
   feeds other assistants.
4. Keep the test server at `SEARCH_INDEXING=off` once production has its own domain.

Checks for code changes: paste a recipe page's HTML into Google's Rich Results Test, and
keep `jsonld.test.ts` / `seo.test.ts` green.
