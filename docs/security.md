# Security and privacy

Target: **OWASP ASVS 4.0 Level 2**. Changes to anything in this document need review from the repository owner.

## Authentication
- **Passwords:** Argon2id (`argon2-cffi`, at least m=64 MiB, t=3, p=1, rehashed when the parameters change). Minimum length 10. Checked against the HaveIBeenPwned k-anonymity range API (fails open if the service is unavailable, and logs that it did).
- **Access tokens:** JWTs signed with EdDSA (Ed25519), lifetime 15 min. Claims: `sub`, `role`, `sid`, `amr`, `iat`, `exp`, `kid`. Keys rotate, and the API holds two active public keys during rotation.
- **Refresh tokens:** 256-bit random opaque values. Only their SHA-256 hash is stored. They are **rotated on every use**. If a token that was already used is presented again, the whole family is revoked (reuse detection). Lifetime is 30 days sliding, or 12 h for admin.
- **OAuth:** Google and Apple ID tokens are verified server-side against the provider's JWKS, checking `aud`, `iss`, expiry and `nonce`. Accounts are linked by verified email only.
- **MFA:** TOTP is required for all staff roles and optional for members (later). Admin routes require `amr` to contain `mfa`.
  - Enrolling (`/v1/auth/mfa/totp/setup` then `/confirm`) is open to staff roles only. The 160-bit secret is stored AES-256-GCM encrypted with `MFA_ENCRYPTION_KEY` (bound to the user id), and shown once.
  - Passing the second step (`/v1/auth/mfa/verify`, or `confirm`) ends the current session and starts a new one whose refresh tokens carry `amr = [pwd, mfa]` and last `ADMIN_REFRESH_TTL_HOURS` (12 h). Codes allow ±1 step of drift, and each code (and any older one) works once. Both endpoints are rate limited per IP and per account.
  - Lost phone: an operator runs `python -m app.cli reset-mfa --email …` on the server, which also signs the account out everywhere. Staff roles are granted the same way (`set-role`). Both write to the audit log as `operator`.
- **Account enumeration:** login and password reset return the same response whether or not the account exists, and login always runs one Argon2 verification so timing matches. Registration necessarily reveals that an email is taken (`409 email_taken`). This is mitigated by per-IP rate limits.
- **Email tokens** are single-use, hashed, and expire after 1 h (reset) or 24 h (verify).

## Authorization
- Default deny. Every route declares an auth dependency, and a CI test checks that every route has one.
- Ownership checks live in the service layer (`ensure_can_edit(recipe, user)`), not in routers.
- Private and unlisted recipes, hidden content and blocked users return **404** to users who are not allowed to see them.
- Admin actions are re-checked against the role on every request, so the system never trusts a role cached in the client.

## Input and output
- Pydantic validates all input: maximum lengths, `extra="forbid"`, and enum checks.
- User Markdown is rendered with an allow-list sanitizer (no raw HTML) on both server and client.
- Uploads are presigned PUTs to object storage with a size limit and content type enforced in the policy. The worker sniffs the real type, re-encodes the image (which strips EXIF and GPS data and defeats polyglot files), and rejects anything that is not an image. Step videos are probed first (MP4/MOV or WebM only, a real video stream, at most one minute and 4096 × 4096), then re-encoded by ffmpeg with file-only input and a time limit into a fresh H.264 MP4 with all metadata removed; the original is deleted.
- URLs (source URLs, profile links) must be `http` or `https`. They are rendered with `rel="nofollow ugc noopener"`.
- SQL is executed only through the SQLAlchemy Core/ORM. Raw SQL must use bound parameters.

## Transport and headers
- HTTPS only, HSTS (preload after launch), TLS 1.2 or newer.
- Web and admin apps use a strict CSP (with nonces), `X-Content-Type-Options`, `Referrer-Policy: strict-origin-when-cross-origin`, `Permissions-Policy` (camera only where needed), and `frame-ancestors 'none'`.
- CORS: an explicit allow-list of origins per environment. Never `*` combined with credentials.

## Secrets
- Local secrets go in `.env`, which is git-ignored. Deployed environments read them from the cloud secret manager, injected at runtime.
- `gitleaks` runs in pre-commit and CI.
- Signing keys, OAuth secrets and database passwords rotate at least yearly, and immediately if a leak is suspected. The runbook is in operations.md.

## Data protection and privacy
- **PII inventory:** email, IP addresses (in logs and refresh tokens), device tokens, avatar images, optional location in photos (stripped). Nothing else is collected.
- **Logs** never contain emails, tokens, passwords or request bodies. IP addresses in application logs are truncated.
- **Retention:** soft-deleted accounts are purged after 30 days. Refresh tokens are deleted after expiry plus 7 days. Audit logs are kept for 2 years.
- **Rights:** export (`POST /me/export`) and delete (`DELETE /me`). Both are self-serve.
- **Analytics** load only after consent (web), with an opt-in on mobile (App Tracking Transparency where required).
- **Children:** the terms set a minimum age of 13 (16 in the EU where applicable).

## Abuse and moderation
- Rate limits are described in the API guidelines. New accounts (< 24 h old) have tighter limits on comments and follows.
- Spam heuristics: link density, duplicate content, and burst detection. Anything suspicious is automatically put into `under_review`.
- Reporting and blocking are available everywhere. Moderation targets: first response < 24 h, and < 1 h for severe categories.
- Copyright: there is a DMCA/notice-and-takedown contact and process, documented in the terms.

## Supply chain and CI
- Lockfiles are committed: `uv.lock`, `pnpm-lock.yaml`, `pubspec.lock`.
- Dependabot keeps dependencies and GitHub Actions up to date.
- CI runs `pip-audit`, `pnpm audit`, Trivy (container images) and CodeQL (Python + JS/TS).
- Containers: minimal base images, non-root user, read-only filesystem where possible.

## Threat model (summary)
| Asset | Threat | Control |
|---|---|---|
| User accounts | Credential stuffing | Rate limits, breached-password check, (later) MFA for members |
| Refresh tokens | Theft and replay | Rotation, reuse detection, httpOnly cookies on web, secure storage on mobile |
| Admin console | Takeover leads to platform-wide damage | MFA, separate domain, short sessions, audit log, optional IP allow-list |
| User content | XSS via recipe or comment text | No HTML, sanitized Markdown, CSP |
| Uploads | Malware or malicious files, privacy leaks | Re-encode, EXIF strip, type sniffing, size limits |
| Database | Data loss | PITR, restore drills, least-privilege DB roles |
| Private recipes | IDOR | Service-layer checks, 404 on denial, dedicated tests |
