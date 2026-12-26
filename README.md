# InsuRisk — Insurance Management System

[![Java](https://img.shields.io/badge/Java-8-orange.svg)](https://www.oracle.com/java/technologies/javase/javase8-archives.html)
[![Maven](https://img.shields.io/badge/Maven-WAR%20build-C71A36.svg)](pom.xml)
[![Jersey JAX-RS](https://img.shields.io/badge/Jersey-1.19.4%20JAX--RS-blue.svg)](https://jersey.github.io/)
[![Tomcat](https://img.shields.io/badge/Apache%20Tomcat-9-F8DC75.svg)](https://tomcat.apache.org/)
[![MySQL](https://img.shields.io/badge/MySQL-8.0.33-4479A1.svg)](https://www.mysql.com/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Maven Build](https://github.com/AnkitCheripally/InsuRisk/actions/workflows/maven-build.yml/badge.svg)](https://github.com/AnkitCheripally/InsuRisk/actions/workflows/maven-build.yml)

Built by Ankit Cheripally as an independent project. It is not affiliated with, endorsed by, or built for my employer.

Published in IJARCS (2025).

## What it does

InsuRisk is a Java web application for selling and managing insurance policies. Customers self-register, log in, browse policies, buy them, and view or update their details. Admins manage the policy catalogue (add/edit/delete) and can see customers and expired purchases.

Two things make it more than a standard CRUD exercise:

1. **A custom Java Reflection auto-ORM.** No Hibernate/JPA and no hand-written schema. At startup the app inspects annotated model classes and generates the MySQL tables itself.
2. **An optional MetaMask payment hook** on the purchase flow, implementing the payment design from the paper as progressive enhancement over the normal form POST (details and honest limits below).

## Architecture

### Custom Java Reflection Auto-ORM

- `Annotations/ClassMetadata` (`tableName`) on a model class and `Annotations/Column` (`name`, `type`, `isPrimaryKey`, `isForeignKey`, `references`, `autoIncrement`, `unique`) on its fields are read at RUNTIME retention via `java.lang.reflect.Field`.
- `DatabaseManager/ReflectionManager.createTable()` builds `CREATE TABLE IF NOT EXISTS …` DDL from those annotations — primary keys, `AUTO_INCREMENT`, `UNIQUE`, and foreign keys included.
- There is intentionally no `schema.sql`; the reflection engine owns the schema. The only manual SQL is the optional first-admin seed in [`database/seed_admin.sql`](database/seed_admin.sql).

### Web core

Classic MVC: JSP views, `@WebServlet` controllers, and a Jersey (JAX-RS 1.x) REST resource, talking to MySQL 8 over JDBC with `PreparedStatement` throughout.

### MetaMask payment hook (`src/main/webapp/js/web3-pay.js`)

Requires the MetaMask browser extension: when it is installed, buying a policy automatically opens the MetaMask payment popup for approval; without the extension, the standard purchase flow continues.

- **No wallet** (`window.ethereum` absent): the purchase proceeds exactly as the standard form POST.
- **Wallet present, no recipient configured** on the form (`data-web3-recipient`): the account connects, its address is shown, and the standard purchase continues. This is the default state as shipped — a demo connect, not a payment.
- **Wallet + recipient configured:** the premium is sent as an ETH transaction via `eth_sendTransaction`, the transaction hash is recorded in a hidden `web3TxHash` field, and the form submits.
- **User rejects in MetaMask:** the purchase is aborted and nothing is submitted.

Honest limits: it talks to the EIP-1193 provider (`window.ethereum`) directly — there is no Web3.js/ethers dependency, no smart contract, and no on-chain verification on the server. The INR→ETH conversion uses a fixed placeholder rate for local/Ganache testing only. Treat this as a working client-side hook for the paper's design, not a production payment integration.

### Roles

| Role | Entry | Capabilities |
|---|---|---|
| Customer | `customer.jsp` / `login.jsp` / `register.jsp` | Register, log in (Customer ID or email), buy policies, view my policies/details, update info |
| Admin | `adminlogin.jsp` → `admin.jsp` | Policy CRUD (`add`/`edit`/`delete`, including `editPolicy.jsp`), list customers, list expired-policy purchases |

Passwords are Base64-encoded at rest in this prototype — that is not production hashing. See [SECURITY.md](SECURITY.md); upgrading to BCrypt is tracked in issue #8.

## Tech stack

| Component | Version | Notes |
|---|---|---|
| Java | 8 (source/target pinned in `pom.xml`) | `javax.xml.bind` usage ties this to Java 8 |
| Maven | WAR packaging, `<finalName>insuranceMavenJerseyServer1</finalName>` | `mvn clean package` → `target/insuranceMavenJerseyServer1.war` |
| Jersey (`jersey-servlet`, `jersey-json`, `jersey-client`) | 1.19.4 | `ServletContainer` mapped to `/webresources/*` in `web.xml` |
| Servlet API / JSTL | 3.0.1 (provided) / 1.2 | Provided by Tomcat 9 |
| MySQL Connector/J | 8.0.33 | `com.mysql.cj.jdbc.Driver` |
| org.json | 20240303 | Reload-check JSON responses |
| JUnit Jupiter / JUnit 4 | 5.7.0 / 4.13.1 (test) | Declared, but no tests ship yet — see limitations |
| Runtime | Apache Tomcat 9 + MySQL 8 | Database name: `insurance_db` |

Database credentials are externalised: `DatabaseManager` loads `db.url` / `db.username` / `db.password` from `src/main/resources/db.properties` (git-ignored; start from `db.properties.example`), overridable by `-Ddb.*` system properties or `DB_URL` / `DB_USERNAME` / `DB_PASSWORD` environment variables. Never commit `db.properties`.

## Routes & API

### Servlets

| Path | Methods | Modes / params | Behaviour |
|---|---|---|---|
| `/login` (`LoginServlet1`) | POST | `mode=customer` (`userId` or `email` + `password`); `mode=admin` (`userId` + `password`) | Customer → `customer.jsp` (session + `loggedIn` cookie); Admin → `admin.jsp` |
| `/main` (`MainServlet1`) | POST | `mode=register` · `mode=buy_policy` (`policyId`) · `mode=update_info` · `mode=view_my_policy` · `checkReload=true` | Register/buy/update customer & purchases |
| `/main` (`MainServlet1`) | GET | `mode=view_my_policy` · `mode=view_my_details` | `mypolicy.jsp` / `viewcustomer.jsp`; default → `customer.jsp` |
| `/AdminServlet` (`AdminServlet`) | GET, POST | `mode=add` · `mode=edit` · `mode=delete` · `checkReload=true` | Admin policy CRUD; edit forwards to `editPolicy.jsp` |

### REST (Jersey)

| Path | Method | Produces | Behaviour |
|---|---|---|---|
| `/webresources/myresource` (`jerseySTMS.MyResource`) | GET | `application/json` | Returns `List<Customer>` as JSON |

## Project structure

```
insuranceMavenJerseyServer1/
├── pom.xml
├── database/
│   └── seed_admin.sql            # optional first-admin seed (no CREATE TABLE)
├── scripts/
│   ├── setup.ps1 · setup.sh      # preflight checks (see Quick start)
│   └── README.md
├── src/main/
│   ├── java/
│   │   ├── Annotations/          # @ClassMetadata, @Column, ReflectiveClass
│   │   ├── Main/                 # AppStartupListener, Admin/Login/Main servlets
│   │   ├── DatabaseManager/      # DatabaseManager, ReflectionManager, …
│   │   ├── Admin/ Customer/ InsurancePolicy/   # @ClassMetadata models
│   │   ├── jerseySTMS/           # MyResource (JAX-RS)
│   │   ├── Interface/            # StatementExecutor
│   │   └── UserDataFile/         # legacy helper
│   ├── resources/
│   │   └── db.properties.example # copy → db.properties (git-ignored)
│   └── webapp/                   # JSPs, js/web3-pay.js, WEB-INF/web.xml
├── .github/
│   ├── workflows/maven-build.yml # CI: JDK 8 Maven package on push/PR to main
│   └── PULL_REQUEST_TEMPLATE.md
├── CONTRIBUTING.md · SECURITY.md · LICENSE (MIT)
└── README.md
```

## Quick start

**Prerequisites:** JDK 8, Maven, MySQL 8 running, Apache Tomcat 9.

1. Clone:
   ```bash
   git clone https://github.com/AnkitCheripally/InsuRisk.git
   cd InsuRisk
   ```
2. Run the preflight script for your OS — Windows (PowerShell): `.\scripts\setup.ps1` · macOS/Linux: `chmod +x scripts/setup.sh && ./scripts/setup.sh`. It checks your Java/Maven/MySQL setup and helps you create the git-ignored `db.properties`. It is a preflight helper, not a full installer: it does not deploy to Tomcat or start the app. See [`scripts/README.md`](scripts/README.md) for options, including a dry-run mode.
3. Create the empty database (tables are created by the reflection engine on startup, not by SQL files):
   ```sql
   CREATE DATABASE IF NOT EXISTS insurance_db;
   ```
4. Build and deploy: `mvn clean package` produces `target/insuranceMavenJerseyServer1.war`; deploy it to Tomcat 9 (or import into Eclipse as a Maven project and Run As → Run on Server).
5. Optionally seed the first admin using [`database/seed_admin.sql`](database/seed_admin.sql) after first startup, then change that credential before any non-local use. The seed values live in that file for local setup only; they are deliberately not reproduced here.
6. Open `http://localhost:8080/insuranceMavenJerseyServer1/customer.jsp` and register a customer to try the flow.

To try the MetaMask hook end-to-end, set `data-web3-recipient` on the buy forms in `customer.jsp` to a wallet you control and point MetaMask at a local Ganache network. Without that, the hook stays in demo-connect mode.

## CI

GitHub Actions ([`.github/workflows/maven-build.yml`](.github/workflows/maven-build.yml)) builds the WAR with Temurin JDK 8 on every push and pull request to `main`. It currently packages with tests skipped (`-DskipTests`) because no automated tests ship yet — the badge above reflects build health, not test coverage.

## Known limitations

- Passwords are Base64-encoded, not hashed. Prototype only; BCrypt upgrade tracked in issue #8.
- No automated tests yet, despite JUnit being declared in the POM. CI therefore verifies compilation/packaging only.
- Jersey 1.x is legacy. A modernisation path would be Jersey 2/3 with `jakarta.*`, or Spring Boot — out of scope for this snapshot.
- No CSRF protection or HTTPS enforcement; session handling is basic, as originally built.
- The MetaMask hook has no smart contract, no server-side transaction verification, and a placeholder exchange rate. Demo-grade by design.

## Contributing, security, license

- Branches/PRs: see [CONTRIBUTING.md](CONTRIBUTING.md).
- Vulnerabilities: see [SECURITY.md](SECURITY.md) — please report privately, and never commit secrets.
- License: **MIT** — see [LICENSE](LICENSE).

## Author

Ankit Cheripally — independent project.
