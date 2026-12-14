# Staging traffic

A systemd timer on the staging server has the test accounts use the site through the public API,
so staging always has something going on: new recipes with credited photos, likes, saves,
ratings, comments and answers to them, "I cooked this" posts and follows, plus the browsing that
goes with them. It is `apps/api/app/tools/daily_traffic.py`, run inside the image the API runs.
Nothing writes to the database directly, and no content or password is in the repository.

**When:** every two hours from 09:00 to 21:00 Israel time Sunday to Thursday, and at 09:00,
11:00 and 13:00 on Friday, each up to 40 minutes late at random. Nothing runs from Friday
15:00 to the end of Saturday. A run posts 6 or 7 recipes and does 25 to 40
other things (`--recipes`, `--actions`). Pool recipes go up first. Once they are all up, members
post their own versions of them (a new title and a note) or fork them, and once the helper has
more than 300 recipes up (`--keep`) it deletes the oldest of those copies. Like real members,
most recipes get a cover photo and many get a few step photos, and most "I cooked this" posts
come with a photo. Recipes it posted earlier without photos get them in a later run, edited by
their own authors through the API.

## Set up

Everything the helper reads lives in `~/crispai-traffic` on the server (`TRAFFIC_DIR` to move it):

| File | What |
|---|---|
| `traffic.env` | `TRAFFIC_BASE_URL=https://...` (the API root the site uses) and one password variable per account, `NAME=value` with no quotes. chmod 600. |
| `accounts.json` | `{"dana": {"login": "dana_quick", "password_env": "DANA_PASSWORD"}, ...}` |
| `pool.json` | The recipes, comments, notes and photos to use (format in [apps/api/README.md](../../apps/api/README.md#clearing-test-content-and-daily-traffic)). Every photo needs a credit line. `build-pool.sh` makes it. |
| `state.json` | Written by the helper. Delete it to let the pool be posted again. |

```bash
infra/traffic/build-pool.sh       # pool.json: old staging recipes from git history + free photos
infra/traffic/run.sh traffic      # one run by hand, to check the settings
infra/traffic/install.sh          # install and start the timer
journalctl -u crispai-traffic.service -n 30
infra/traffic/install.sh remove   # stop it
```

## Clearing the test content

`infra/traffic/run.sh clear` signs in as every account in `accounts.json` and deletes what they
posted: their recipes (drafts and forks too), their collections, and their comments, cooked
posts, likes, saves and ratings on other people's recipes. It asks first (`--yes` skips that)
and prints what it deleted. Accounts and follows are kept, and other people's recipes are not
touched.
