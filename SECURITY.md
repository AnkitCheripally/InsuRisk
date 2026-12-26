# Security Policy — InsuRisk

## Credential handling (current design)

- Database credentials are **externalised**: `DatabaseManager` loads
  `db.url` / `db.username` / `db.password` from the git-ignored
  `src/main/resources/db.properties` (create it from
  `db.properties.example`). System properties (`-Ddb.*`) and env vars
  (`DB_URL`/`DB_USERNAME`/`DB_PASSWORD`) can override it.
- **Never commit** `db.properties`, `.env`, WAR files, or any real password,
  API key, or token. `.gitignore` blocks the obvious paths — it is a safety
  net, not a substitute for review. If a secret is ever committed, rotate it
  immediately; history rewriting alone is not enough.
- Table DDL needs no SQL files: the Reflection engine
  (`AppStartupListener` → `ReflectionManager`) creates tables at startup.
  The only seeded row is the documented first admin in
  `database/seed_admin.sql` (Admin ID `ADM45812`, password `admin` — change
  it after first login in any non-local deployment).

## Known weakness: password storage (academic prototype)

Passwords are **Base64-encoded, not hashed** (`Base64EncoderDecoder` in
`Admin`, `Customer`, `DatabaseManager`). Base64 is reversible by anyone and
provides **no** protection. This is acceptable only for the published
coursework prototype running locally.

**Production roadmap:** replace Base64 with a salted, adaptive hash
(BCrypt or Argon2id, e.g. via Spring Security's `PasswordEncoder` or the
Bouncy Castle / `bcrypt` libraries), migrate stored values on next login,
add per-account lockout/rate-limiting on `/login`, CSRF tokens on all POST
forms, and serve exclusively over HTTPS.

## Other notes

- All SQL in `DatabaseManager` uses `PreparedStatement` parameters — keep it
  that way; never concatenate user input into SQL.
- The legacy `UserDataFile.FileWriterUtility` is a no-op for credential
  writes; do not reintroduce plaintext credential files.

## Reporting a vulnerability

Please report privately — open a **GitHub private vulnerability report** or
contact the maintainer through GitHub instead of filing a public issue.
Include: affected file/route, steps to reproduce, impact, and suggested fix.
Expect an acknowledgement within a few days; academic-project timelines apply.
Do not access or exfiltrate data beyond what is needed to confirm the issue.
