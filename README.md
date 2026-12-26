# InsuRisk — Crypto-Powered Insurance Management System

[![Java](https://img.shields.io/badge/Java-8-orange.svg)](https://www.oracle.com/java/technologies/javase/javase8-archives.html)
[![Maven](https://img.shields.io/badge/Maven-WAR%20build-C71A36.svg)](pom.xml)
[![Jersey JAX-RS](https://img.shields.io/badge/Jersey-1.19.4%20JAX--RS-blue.svg)](https://jersey.github.io/)
[![Tomcat](https://img.shields.io/badge/Apache%20Tomcat-9-F8DC75.svg)](https://tomcat.apache.org/)
[![MySQL](https://img.shields.io/badge/MySQL-8.0.33-4479A1.svg)](https://www.mysql.com/)
[![JSP](https://img.shields.io/badge/JSP-Servlet%20%7C%20JSTL%201.2-green.svg)](#tech-stack)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Maven Build](https://github.com/AnkitCheripally/InsuRisk/actions/workflows/maven-build.yml/badge.svg)](https://github.com/AnkitCheripally/InsuRisk/actions/workflows/maven-build.yml)

> **InsuRisk: Revolutionizing Insurance with Crypto-Powered Transactions** — B.Tech Major Project by **Ankit Cheripally**.
> Peer-reviewed and accepted in **IJARCS, Volume 16, Issue III (May–June 2025), Paper ID: 7240**.

## Executive summary

InsuRisk is a Java web application for selling and managing insurance policies.
Customers self-register, log in, browse policies, buy them, and view/update their
details; admins manage the policy catalogue (add/edit/delete) and see customers
and expired purchases. Two ideas distinguish the project:

1. **A custom Java Reflection "auto-ORM"** — no Hibernate/JPA and no hand-written
   schema. At server startup the app inspects annotated model classes and
   generates/evolves the MySQL tables itself (see below).
2. **A Web3 payment design from the published paper** — the IJARCS paper designs
   crypto-powered (Ethereum/MetaMask) policy transactions on top of this Web2
   core. ⚠️ *Accuracy note:* `main` contains **no Web3.js / MetaMask code**; the
   working code is the Servlet/JSP + Jersey + JDBC core. A non-breaking
   MetaMask hook implementing the paper's flow (`js/web3-pay.js`: `window.ethereum`
   connect + `eth_sendTransaction` on purchase, graceful fallback when no wallet
   is present) lives on branch **`feature/metamask-web3`** pending review — see
   also [Quick start](#quick-start-eclipse--tomcat-9--mysql-8) step 8.

## Architecture highlights

### Custom Java Reflection Auto-ORM (the core of this project)

```
Tomcat starts
  └─ Main.AppStartupListener            (@WebListener, ServletContextListener)
       └─ DatabaseManager.createTables()
            ├─ ReflectionManager.createTable(Customer.class)        → customers
            ├─ ReflectionManager.createTable(InsurancePolicy.class) → policies
            ├─ ReflectionManager.createTable(Admin.class)           → admins
            └─ DatabaseManager.createPurchases()                    → purchases (FKs)
```

- `Annotations/ClassMetadata` (`tableName`) on a model class and
  `Annotations/Column` (`name`, `type`, `isPrimaryKey`, `isForeignKey`,
  `references`, `autoIncrement`, `unique`) on its fields are read at **RUNTIME**
  retention via `java.lang.reflect.Field`.
- `DatabaseManager/ReflectionManager.createTable()` builds
  `CREATE TABLE IF NOT EXISTS …` DDL from those annotations — primary keys,
  `AUTO_INCREMENT`, `UNIQUE`, and foreign keys included.
- **There is intentionally no `schema.sql`.** Do not add `CREATE TABLE`
  statements by hand; the reflection engine owns the schema. The only manual
  SQL is seeding the first admin ([`database/seed_admin.sql`](database/seed_admin.sql)).

### Hybrid Web2 core

Classic MVC: JSP views + `@WebServlet` controllers + a Jersey (JAX-RS 1.x) REST
resource, talking to MySQL 8 over JDBC (`PreparedStatement` throughout).

### Role-based access

| Role | Entry | Capabilities |
|---|---|---|
| Customer | `customer.jsp` / `login.jsp` / `register.jsp` | Register, log in (Customer ID or email), buy policies, view my policies/details, update info |
| Admin | `adminlogin.jsp` → `admin.jsp` | Policy CRUD (`add`/`edit`/`delete`), list customers, list expired-policy purchases |

Passwords are Base64-encoded at rest in this academic prototype — see
[SECURITY.md](SECURITY.md) for why that is **not** production hashing and the
BCrypt/Argon2 roadmap.

## Tech stack (exact versions from `pom.xml`)

| Component | Version | Notes |
|---|---|---|
| Java | 8 (source/target pinned in `pom.xml`) | `javax.xml.bind` usage ties this to Java 8 |
| Maven | WAR packaging, `<finalName>insuranceMavenJerseyServer1</finalName>` | `mvn clean package` → `target/insuranceMavenJerseyServer1.war` |
| Jersey (`jersey-servlet`, `jersey-json`, `jersey-client`) | 1.19.4 | `ServletContainer` mapped to `/webresources/*` in `web.xml` |
| Servlet API / JSTL | 3.0.1 (provided) / 1.2 | Provided by Tomcat 9 |
| MySQL Connector/J | 8.0.33 | `com.mysql.cj.jdbc.Driver` |
| org.json | 20240303 | Reload-check JSON responses |
| commons-discovery | 0.5 | Legacy transitive-era dependency |
| JUnit Jupiter / JUnit 4 | 5.7.0 / 4.13.1 (test) | No tests ship in `src/test` yet |
| Runtime (not in POM) | Apache Tomcat 9 + MySQL 8 | DB name: **`insurance_db`** |

Database credentials are **externalised**: `DatabaseManager` loads
`db.url` / `db.username` / `db.password` from `src/main/resources/db.properties`
(git-ignored; start from `db.properties.example`), overridable by `-Ddb.*`
system properties or `DB_URL` / `DB_USERNAME` / `DB_PASSWORD` env vars.

## Routes & API

### Servlets (`@WebServlet` + `web.xml` declarations)

| Path | Methods | Modes / params | Behaviour |
|---|---|---|---|
| `/login` (`LoginServlet1`) | POST | `mode=customer` (`userId` or `email` + `password`); `mode=admin` (`userId`=Admin ID + `password`) | Customer → `customer.jsp` (session + `loggedIn` cookie); Admin → `admin.jsp` |
| `/main` (`MainServlet1`) | POST | `mode=register` · `mode=buy_policy` (`policyId`) · `mode=update_info` · `mode=view_my_policy` · `checkReload=true` | Register/buy/update customer & purchases; forwards to `registerSuccessful.jsp` / `customer.jsp` / `mypolicy.jsp` |
| `/main` (`MainServlet1`) | GET | `mode=view_my_policy` · `mode=view_my_details` | `mypolicy.jsp` / `viewcustomer.jsp`; default → `customer.jsp` |
| `/AdminServlet` (`AdminServlet`) | GET, POST | `mode=add` (`pname`,`pamount`,`pdetails`) · `mode=edit` (`pid`,…) · `mode=delete` (`id`) · `checkReload=true` | Admin policy CRUD; default → `admin.jsp`; reload-check returns `{"needReload":…}` JSON |

### REST (Jersey)

| Path | Method | Produces | Behaviour |
|---|---|---|---|
| `/webresources/myresource` (`jerseySTMS.MyResource`) | GET | `application/json` | Returns `List<Customer>` as JSON |

Pages: `index.jsp` (welcome file), `login.jsp`, `adminlogin.jsp`, `register.jsp`,
`registerSuccessful.jsp`, `customer.jsp`, `mypolicy.jsp`, `viewcustomer.jsp`,
`updatecustomerinfo.jsp`, `addpolicy.jsp`, `admin.jsp`, `logout.jsp`, plus
shared `navbar.jsp` / `footer.jsp` and catalogue pages `lifeInsurance.jsp`,
`healthInsurance.jsp`, `vehicleInsurance.jsp`.

## Project structure

```
insuranceMavenJerseyServer1/
├── pom.xml                                   # WAR, finalName=insuranceMavenJerseyServer1
├── database/
│   └── seed_admin.sql                        # CREATE DATABASE + 1 admin INSERT IGNORE (no CREATE TABLE!)
├── scripts/
│   └── setup.ps1 · setup.sh                  # 1-command preflight (Java/Maven/MySQL/db.properties/DB)
├── src/main/
│   ├── java/
│   │   ├── Annotations/                      # @ClassMetadata, @Column, ReflectiveClass
│   │   ├── Main/                             # AppStartupListener, Admin/Login/Main servlets
│   │   ├── DatabaseManager/                  # DatabaseManager, ReflectionManager, …
│   │   ├── Admin/  Customer/  InsurancePolicy/   # @ClassMetadata models
│   │   ├── jerseySTMS/                       # MyResource (JAX-RS)
│   │   ├── Interface/                        # StatementExecutor
│   │   └── UserDataFile/                     # legacy helper (no-op credential writes)
│   ├── resources/
│   │   └── db.properties.example             # copy → db.properties (git-ignored)
│   └── webapp/                               # JSPs + WEB-INF/web.xml (Jersey + listener)
├── .github/PULL_REQUEST_TEMPLATE.md
├── CONTRIBUTING.md · SECURITY.md · LICENSE (MIT)
└── README.md
```

## ⚡ Quick Start (1-Command Setup)

Clone the repo, then run the preflight script for your OS — Windows (PowerShell):
`.\scripts\setup.ps1` · macOS/Linux: `chmod +x scripts/setup.sh && ./scripts/setup.sh`
(optional `--seed-admin` / `-SeedAdmin` also seeds the first admin once Tomcat has run, and `--dry-run` / `-DryRun` previews without changing anything).

The script checks your Java (JDK 8+) and Maven installations, verifies MySQL 8 is running on port 3306, interactively writes your git-ignored `src/main/resources/db.properties`, and safely creates the empty `insurance_db` database. Once Tomcat starts, InsuRisk's Java Reflection engine (`ReflectionManager`) automatically creates all tables (`customers`, `policies`, `admins`, `purchases`) — the script never creates tables by hand. Manual Eclipse steps follow below for IDE users.

## Quick start (Eclipse + Tomcat 9 + MySQL 8)

**Prerequisites:** JDK 8, Eclipse IDE for Enterprise Java Developers (with
WTP/M2E), Apache Tomcat v9.0 registered in Eclipse, MySQL 8 running.

1. Clone:
   ```bash
   git clone https://github.com/<USERNAME>/InsuRisk.git
   cd InsuRisk
   ```
2. Create the empty database (tables are **not** created by SQL files):
   ```sql
   CREATE DATABASE IF NOT EXISTS insurance_db;
   ```
   *Upgrading from the original project? Its code pointed at `advanced_db`
   (`root`/`root`); this repo defaults to `insurance_db` via `db.properties`.*
3. Configure credentials — copy `src/main/resources/db.properties.example` →
   `src/main/resources/db.properties` and set your local MySQL user/password.
   Never commit `db.properties`.
4. In Eclipse: **File → Import → Maven → Existing Maven Projects** → select the
   cloned folder → **right-click → Maven → Update Project**.
5. **Right-click project → Run As → Run on Server → Apache Tomcat v9.0.**
   On startup the reflection engine creates the tables — verify the console:
   `customers table created`, `policies table created`, `admins table created`,
   `Purchases table created successfully.`
6. Seed the initial admin (once, after first startup):
   ```sql
   INSERT INTO admins (admin_id, username, password) VALUES ('ADM45812', 'admin', 'YWRtaW4=');
   ```
   i.e. Admin ID `ADM45812`, password `admin` (Base64). See [`database/seed_admin.sql`](database/seed_admin.sql).
7. Open **http://localhost:8080/insuranceMavenJerseyServer1/customer.jsp**
   (you'll be redirected to `login.jsp` until logged in; register a customer
   via **Register** first).
8. *Optional — paper's Web3 extension:* install MetaMask, add a local Ganache
   network (RPC `http://127.0.0.1:7545`) and import a Ganache account. No shipped
   code calls it yet — it is the integration point described in the IJARCS paper.

**CLI alternative:** with Maven 3.8+ and JDK 8: `mvn clean package` produces
`target/insuranceMavenJerseyServer1.war` for deployment to any Tomcat 9.

## Known limitations (honest list)

- Base64 "encoding" of passwords — prototype only; use BCrypt/Argon2 in production ([SECURITY.md](SECURITY.md)).
- No automated tests ship yet; a few original coursework rough edges remain (the missing `editPolicy.jsp` is fixed on branch `fix/edit-policy-jsp`).
- Jersey is 1.x (legacy); a modernisation path is Jersey 2/3 + `jakarta.*`, or Spring Boot — out of scope for this snapshot.
- No CSRF protection, no HTTPS enforcement, session handling is cookie/basic as in the original.

## Contributing, security, license

- Branches/PRs: see [CONTRIBUTING.md](CONTRIBUTING.md) (`main` protected;
  `feature/<name>`, `fix/<name>`, `docs/<name>`; Conventional Commits).
- Vulnerabilities: see [SECURITY.md](SECURITY.md) — please report privately,
  never commit secrets.
- License: **MIT** — see [LICENSE](LICENSE).

## Author & research

**Ankit Cheripally** — B.Tech Major Project.
*InsuRisk: Revolutionizing Insurance with Crypto-Powered Transactions*,
accepted in **IJARCS Vol. 16, Issue III, May–June 2025, Paper ID: 7240**.
