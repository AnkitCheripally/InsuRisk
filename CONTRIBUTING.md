# Contributing to InsuRisk

Thanks for your interest! This is an academic open-source project (IJARCS
Vol. 16, Issue III, Paper ID: 7240); contributions that keep the Reflection
auto-ORM architecture intact and the Eclipse/Tomcat/MySQL setup working are
very welcome.

## Branching (Git Flow style)

- `main` — protected, always deployable. Never push directly; merge via PR.
- `feature/<short-name>` — new functionality (e.g. `feature/web3-payment`).
- `fix/<short-name>` — bug fixes (e.g. `fix/admin-login-redirect`).
- `docs/<short-name>` — documentation only (e.g. `docs/setup-screenshots`).

```bash
git checkout main && git pull
git checkout -b feature/my-change
# …work…  mvn clean package  (JDK 8)
git commit -m "feat: describe the change"
git push -u origin feature/my-change   # then open a PR against main
```

## Commits — Conventional Commits

`feat:` · `fix:` · `docs:` · `refactor:` · `test:` · `chore:` — e.g.
`fix: decode Base64 admin password in LoginServlet1`.

## Ground rules

1. **Do not break the reflection engine.** No manual `CREATE TABLE` /
   `schema.sql`; schema flows from `@ClassMetadata`/`@Column` via
   `ReflectionManager` at startup (`AppStartupListener`). Schema changes =
   annotation changes on the model classes.
2. **No secrets in commits.** DB credentials live only in git-ignored
   `src/main/resources/db.properties` (see `db.properties.example`). Run the
   secret scan in the PR template before pushing.
3. Keep Java 8 / Jersey 1.x / Tomcat 9 compatibility unless the PR is
   explicitly a modernisation effort.
4. Verify in Eclipse (Tomcat 9 + MySQL 8): tables auto-create, admin seed
   works (`ADM45812` / `admin`), customer register → login → buy flow works.

## PR checklist

See [`.github/PULL_REQUEST_TEMPLATE.md`](.github/PULL_REQUEST_TEMPLATE.md).

## Reporting bugs / security issues

Bugs: open an issue with steps to reproduce (Eclipse/Tomcat/MySQL versions).
Security: follow [SECURITY.md](SECURITY.md) — private report, no public issue.
