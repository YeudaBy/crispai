"""Push the Google Play store listing for CrispAI through the Play Developer API.

Reads the text of every language folder in apps/mobile/android/play/listing/ (iw-IL is the
default language, en-US a translation) and, when present, the graphics from each folder's
images/ (icon.png, featureGraphic.png, phoneScreenshots/*.png). Then it opens an edit, sets
the app details and each listing, uploads the graphics and commits. With --validate it checks the edit with Google and throws it away instead.

Credentials come from the PLAY_SERVICE_ACCOUNT_JSON environment variable (the JSON key of a
service account invited in Play Console). The key is never printed.

Run it with the API's environment, which already has pyjwt and httpx:

    uv run --project apps/api --no-dev python infra/play/play_listing.py --validate

See docs/play-store.md.
"""

from __future__ import annotations

import argparse
import json
import os
import sys
import time
from pathlib import Path

import httpx
import jwt

PACKAGE = "com.yeudaby.crispai"
ROOT = Path(__file__).resolve().parents[2]
LISTING_DIR = ROOT / "apps/mobile/android/play/listing"
API = f"https://androidpublisher.googleapis.com/androidpublisher/v3/applications/{PACKAGE}"
UPLOAD = f"https://androidpublisher.googleapis.com/upload/androidpublisher/v3/applications/{PACKAGE}"
SCOPE = "https://www.googleapis.com/auth/androidpublisher"

# Play's limits, checked before anything is sent.
LIMITS = {"title.txt": 30, "short_description.txt": 80, "full_description.txt": 4000}
SINGLE_IMAGES = {"icon.png": "icon", "featureGraphic.png": "featureGraphic"}
SCREENSHOT_DIRS = {"phoneScreenshots": "phoneScreenshots"}


def read_listing(language: str) -> dict[str, str]:
    folder = LISTING_DIR / language
    texts = {}
    for name, limit in LIMITS.items():
        text = (folder / name).read_text(encoding="utf-8").strip()
        if not text:
            sys.exit(f"{folder / name} is empty")
        if len(text) > limit:
            sys.exit(f"{folder / name} has {len(text)} characters; Play allows {limit}")
        texts[name] = text
    return {
        "language": language,
        "title": texts["title.txt"],
        "shortDescription": texts["short_description.txt"],
        "fullDescription": texts["full_description.txt"],
    }


def languages(default: str) -> list[str]:
    """The default language first, then every other folder that has a listing."""
    found = sorted(
        folder.name
        for folder in LISTING_DIR.iterdir()
        if (folder / "title.txt").is_file() and folder.name != default
    )
    return [default, *found]


def access_token(key_json: str) -> str:
    key = json.loads(key_json)
    now = int(time.time())
    assertion = jwt.encode(
        {
            "iss": key["client_email"],
            "scope": SCOPE,
            "aud": key["token_uri"],
            "iat": now,
            "exp": now + 3600,
        },
        key["private_key"],
        algorithm="RS256",
    )
    response = httpx.post(
        key["token_uri"],
        data={
            "grant_type": "urn:ietf:params:oauth:grant-type:jwt-bearer",
            "assertion": assertion,
        },
        timeout=30,
    )
    check(response, "get an access token")
    return response.json()["access_token"]


def check(response: httpx.Response, what: str) -> None:
    if response.is_success:
        return
    try:
        message = response.json()["error"]["message"]
    except (ValueError, KeyError, TypeError):
        message = response.text[:500]
    sys.exit(f"Could not {what}: HTTP {response.status_code}: {message}")


def upload_images(client: httpx.Client, edit: str, language: str) -> int:
    folder = LISTING_DIR / language / "images"
    jobs: list[tuple[str, list[Path]]] = []
    for filename, image_type in SINGLE_IMAGES.items():
        if (folder / filename).is_file():
            jobs.append((image_type, [folder / filename]))
    for dirname, image_type in SCREENSHOT_DIRS.items():
        files = (
            sorted((folder / dirname).glob("*.png"))
            if (folder / dirname).is_dir()
            else []
        )
        if files:
            jobs.append((image_type, files))
    count = 0
    for image_type, files in jobs:
        path = f"/edits/{edit}/listings/{language}/{image_type}"
        check(client.delete(API + path), f"clear {image_type}")
        for file in files:
            response = client.post(
                UPLOAD + path,
                params={"uploadType": "media"},
                content=file.read_bytes(),
                headers={"Content-Type": "image/png"},
            )
            check(response, f"upload {file.name} as {image_type}")
            count += 1
    return count


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument(
        "--language", default="iw-IL", help="the default language; others are pushed too"
    )
    parser.add_argument(
        "--contact-email", default=os.environ.get("PLAY_CONTACT_EMAIL", "")
    )
    parser.add_argument("--website", default=os.environ.get("PLAY_WEBSITE", ""))
    parser.add_argument(
        "--validate", action="store_true", help="check the edit, don't commit"
    )
    args = parser.parse_args()

    listings = [read_listing(language) for language in languages(args.language)]
    key_json = os.environ.get("PLAY_SERVICE_ACCOUNT_JSON", "")
    if not key_json:
        sys.exit("PLAY_SERVICE_ACCOUNT_JSON is not set. See docs/play-store.md")

    token = access_token(key_json)
    with httpx.Client(
        headers={"Authorization": f"Bearer {token}"}, timeout=60
    ) as client:
        response = client.post(API + "/edits", json={})
        check(
            response,
            f"open an edit for {PACKAGE} (does the app exist in Play Console?)",
        )
        edit = response.json()["id"]

        details = {"defaultLanguage": args.language}
        if args.contact_email:
            details["contactEmail"] = args.contact_email
        if args.website:
            details["contactWebsite"] = args.website
        check(
            client.patch(f"{API}/edits/{edit}/details", json=details),
            "set the app details",
        )

        images = 0
        for listing in listings:
            language = listing["language"]
            check(
                client.put(f"{API}/edits/{edit}/listings/{language}", json=listing),
                f"set the {language} store listing",
            )
            images += upload_images(client, edit, language)
        names = ", ".join(listing["language"] for listing in listings)

        if args.validate:
            check(client.post(f"{API}/edits/{edit}:validate"), "validate the edit")
            client.delete(f"{API}/edits/{edit}")
            print(
                f"Valid. Listings {names} and {images} image(s) checked, nothing changed."
            )
        else:
            check(client.post(f"{API}/edits/{edit}:commit"), "commit the edit")
            print(
                f"Done. Listings {names} and {images} image(s) are in Play Console."
            )


if __name__ == "__main__":
    main()
