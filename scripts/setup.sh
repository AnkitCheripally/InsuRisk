#!/usr/bin/env bash
# InsuRisk one-command setup / preflight for macOS and Linux.
#
# Checks Java + Maven, verifies MySQL 8 is installed and listening on 3306,
# interactively creates the git-ignored src/main/resources/db.properties,
# creates the empty insurance_db database, and (optionally) seeds the first
# admin. It NEVER creates application tables: Apache Tomcat creates them on
# first startup via InsuRisk's Java Reflection engine (ReflectionManager).
#
# Safe to re-run: existing db.properties is kept, CREATE DATABASE uses
# IF NOT EXISTS, and the admin seed uses INSERT IGNORE.
#
# Usage:
#   ./scripts/setup.sh              interactive setup
#   ./scripts/setup.sh --seed-admin also seed the first admin if tables exist
#   ./scripts/setup.sh --dry-run    print what would happen, change nothing
#
# No administrator/sudo rights required. Password prompts are masked.
set -u

DRY_RUN=0; SEED_ADMIN=0
for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=1 ;;
    --seed-admin) SEED_ADMIN=1 ;;
    *) echo "[WARN] Unknown argument: $arg (ignored)" ;;
  esac
done

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"
PROPS="$REPO_ROOT/src/main/resources/db.properties"
EXAMPLE="$REPO_ROOT/src/main/resources/db.properties.example"
SEED_FILE="$REPO_ROOT/database/seed_admin.sql"
DB_NAME="insurance_db"
DB_HOST="localhost"; DB_PORT="3306"; DB_USER="root"; DB_PASS=""

ok()   { printf '[OK]   %s\n' "$*"; }
warn() { printf '[WARN] %s\n' "$*"; }
fail() { printf '[FAIL] %s\n' "$*" >&2; }
info() { printf '[INFO] %s\n' "$*"; }

echo; echo "=== InsuRisk setup (macOS/Linux) ==="; echo "Repo: $REPO_ROOT"
[ "$DRY_RUN" = 1 ] && warn "Dry-run mode: nothing will be written or executed against MySQL."

# ---------------------------------------------------------------- Java (JDK 8+)
echo; echo "--- 1. Java ---"
JAVA_OK=0
# Resolve a working java/javac: PATH first, then JAVA_HOME / java_home (macOS).
JAVA_BIN=""; JAVAC_BIN=""
if command -v java >/dev/null 2>&1 && java -version >/dev/null 2>&1; then
  JAVA_BIN="$(command -v java)"; JAVAC_BIN="$(command -v javac || true)"
elif [ -n "${JAVA_HOME:-}" ] && [ -x "$JAVA_HOME/bin/java" ]; then
  JAVA_BIN="$JAVA_HOME/bin/java"; JAVAC_BIN="$JAVA_HOME/bin/javac"
elif [ -x /usr/libexec/java_home ]; then
  JH="$(/usr/libexec/java_home -v 1.8 2>/dev/null || /usr/libexec/java_home 2>/dev/null || true)"
  [ -n "$JH" ] && JAVA_BIN="$JH/bin/java" && JAVAC_BIN="$JH/bin/javac"
fi
if [ -z "$JAVA_BIN" ]; then
  # Fallbacks: broken PATH shim (e.g. Git Bash on Windows) and standard JDK dirs.
  for cand in /c/Program\ Files/Java/jdk*/bin/java /c/Program\ Files/Eclipse\ Adoptium/jdk*/bin/java \
              /usr/lib/jvm/*/bin/java /opt/java*/bin/java "$HOME"/.sdkman/candidates/java/current/bin/java; do
    if [ -x "$cand" ] && "$cand" -version >/dev/null 2>&1; then
      JAVA_BIN="$cand"; JAVAC_BIN="$(dirname "$cand")/javac"; break
    fi
  done
fi
if [ -n "$JAVA_BIN" ] && [ -n "$JAVAC_BIN" ] && [ -x "$JAVAC_BIN" ]; then
  JAVA_VER="$("$JAVA_BIN" -version 2>&1 | head -n 1)"
  # Handles modern ("17.0.x") and legacy Java 8 ("1.8.0_421") numbering.
  JAVA_MAJOR="$(printf '%s' "$JAVA_VER" | sed -n 's/.*version "\([0-9][0-9]*\)\.\([0-9][0-9]*\).*/\1 \2/p')"
  set -- $JAVA_MAJOR; [ "${1:-0}" = "1" ] && JAVA_MAJOR="${2:-0}" || JAVA_MAJOR="${1:-0}"
  if [ "$JAVA_MAJOR" -ge 8 ] 2>/dev/null; then
    ok "java: $JAVA_VER ($JAVA_BIN)"; ok "javac: $("$JAVAC_BIN" -version 2>&1 | head -n 1)"; JAVA_OK=1
  else
    fail "Java 8 or newer is required (found: $JAVA_VER)."
  fi
else
  fail "Java/JDK was not found on PATH."
fi
if [ "$JAVA_OK" != 1 ]; then
  fail "Install a JDK first (InsuRisk targets Java 8): https://adoptium.net/"
  fail "Then re-run this script and verify with: java -version && javac -version"
  exit 1
fi

# ---------------------------------------------------------------- Maven (optional)
echo; echo "--- 2. Maven (optional for CLI builds) ---"
if command -v mvn >/dev/null 2>&1; then
  ok "Maven found: $(mvn -v 2>/dev/null | head -n 1)"
  if [ "$DRY_RUN" = 1 ]; then
    info "Dry-run: would offer to run: mvn clean package -DskipTests"
  else
    printf 'Run "mvn clean package -DskipTests" now to verify the WAR builds? [y/N] '
    read -r reply || reply=""
    case "$reply" in [Yy]*)
      if (cd "$REPO_ROOT" && mvn -B clean package -DskipTests); then
        ok "WAR built: target/insuranceMavenJerseyServer1.war"
      else
        fail "Maven build failed - see errors above (Eclipse import may still work)."
      fi ;;
    *) info "Skipped CLI build." ;;
    esac
  fi
else
  info "Maven not found on PATH - that is OK. You can skip the CLI build and import"
  info "the project in Eclipse instead (File > Import > Maven > Existing Maven"
  info "Projects); Eclipse bundles Maven (m2e). Install guide: https://maven.apache.org/install.html"
fi

# ---------------------------------------------------------------- MySQL 8 + port 3306
echo; echo "--- 3. MySQL 8 ---"
PORT_OPEN=0
if command -v mysql >/dev/null 2>&1; then
  ok "mysql client: $(mysql --version 2>&1 | head -n 1)"
else
  warn "mysql CLI client not found on PATH (install MySQL 8: https://dev.mysql.com/downloads/mysql/)."
fi
if command -v nc >/dev/null 2>&1; then
  nc -z localhost 3306 >/dev/null 2>&1 && PORT_OPEN=1
elif (exec 3<>/dev/tcp/localhost/3306) 2>/dev/null; then
  PORT_OPEN=1; exec 3>&- 2>/dev/null || true
fi
if [ "$PORT_OPEN" = 1 ]; then
  ok "Something is listening on port 3306 (MySQL is likely running)."
else
  fail "Port 3306 is not listening - MySQL 8 does not appear to be running."
  info "Install/start it: https://dev.mysql.com/downloads/mysql/ (macOS: brew install mysql && brew services start mysql)"
  info "Continuing: you can still write db.properties now and create the database later."
fi

# ---------------------------------------------------------------- db.properties
echo; echo "--- 4. Database configuration (db.properties) ---"
if [ -f "$PROPS" ]; then
  ok "db.properties already exists - keeping it (delete it and re-run to reconfigure)."
elif [ "$DRY_RUN" = 1 ]; then
  info "Dry-run: would copy db.properties.example -> db.properties and prompt for host/port/user/password."
else
  cp "$EXAMPLE" "$PROPS"
  printf 'MySQL host [default: localhost] '; read -r IN_HOST  || IN_HOST=""
  printf 'MySQL port [default: 3306] ';      read -r IN_PORT  || IN_PORT=""
  printf 'MySQL username [default: root] ';  read -r IN_USER  || IN_USER=""
  printf 'MySQL password (masked): '; read -rs IN_PASS || IN_PASS=""; echo
  [ -n "${IN_HOST:-}" ] && DB_HOST="$IN_HOST"
  [ -n "${IN_PORT:-}" ] && DB_PORT="$IN_PORT"
  [ -n "${IN_USER:-}" ] && DB_USER="$IN_USER"
  DB_PASS="${IN_PASS:-}"
  {
    echo '# LOCAL ONLY - git-ignored, never commit. Generated by scripts/setup.sh.'
    echo "db.url=jdbc:mysql://${DB_HOST}:${DB_PORT}/${DB_NAME}"
    echo "db.username=${DB_USER}"
    echo "db.password=${DB_PASS}"
  } > "$PROPS"
  ok "Wrote $PROPS (db.url=jdbc:mysql://${DB_HOST}:${DB_PORT}/${DB_NAME}, user=${DB_USER})"
  info "This file is listed in .gitignore - double-check before any commit."
fi
if [ -f "$PROPS" ] && [ -z "$DB_PASS" ]; then
  DB_HOST="$(sed -n 's|^db\.url=jdbc:mysql://\([^:/]*\):[0-9]*/.*|\1|p' "$PROPS" | head -n 1)"
  DB_PORT="$(sed -n 's|^db\.url=jdbc:mysql://[^:/]*:\([0-9]*\)/.*|\1|p' "$PROPS" | head -n 1)"
  DB_USER="$(sed -n 's|^db\.username=||p' "$PROPS" | head -n 1)"
  DB_PASS="$(sed -n 's|^db\.password=||p' "$PROPS" | head -n 1)"
  [ -z "$DB_HOST" ] && DB_HOST="localhost"; [ -z "$DB_PORT" ] && DB_PORT="3306"; [ -z "$DB_USER" ] && DB_USER="root"
fi

# Helpers for mysql calls without leaking the password in the process list.
run_mysql() {
  if [ "$DRY_RUN" = 1 ]; then echo "[INFO] (dry-run) mysql $*" ; return 0; fi
  MYSQL_PWD="$DB_PASS" mysql -h "$DB_HOST" -P "$DB_PORT" -u "$DB_USER" "$@"
}

# ---------------------------------------------------------------- Create database
echo; echo "--- 5. Create $DB_NAME database ---"
echo "NOTE: Apache Tomcat will automatically create all tables using InsuRisk's Java Reflection engine on first startup."
if ! command -v mysql >/dev/null 2>&1 || [ "$PORT_OPEN" != 1 ]; then
  warn "Skipping database creation (MySQL client/port unavailable). Run CREATE DATABASE IF NOT EXISTS insurance_db; in MySQL later."
elif [ "$DRY_RUN" = 1 ]; then
  info "Dry-run: would run CREATE DATABASE IF NOT EXISTS $DB_NAME; via mysql CLI."
else
  if run_mysql -e "CREATE DATABASE IF NOT EXISTS $DB_NAME;"; then ok "Database '$DB_NAME' exists."
  else fail "Could not create the database - check host/port/username/password in db.properties."; fi
fi

# ---------------------------------------------------------------- Optional admin seed
echo; echo "--- 6. Admin seed (optional) ---"
WANT_SEED=$SEED_ADMIN
if [ "$SEED_ADMIN" != 1 ] && [ "$DRY_RUN" != 1 ]; then
  printf 'Seed the first admin now (admin / admin)? Only works AFTER Tomcat has created the tables [y/N] '
  read -r reply || reply=""; case "$reply" in [Yy]*) WANT_SEED=1 ;; esac
fi
if [ "$DRY_RUN" = 1 ]; then
  info "Dry-run: would check for the admins table, then run database/seed_admin.sql (INSERT IGNORE)."
elif [ "$WANT_SEED" = 1 ] && command -v mysql >/dev/null 2>&1 && [ "$PORT_OPEN" = 1 ]; then
  TABLE_EXISTS="$(run_mysql -N -e "SELECT COUNT(*) FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_SCHEMA='$DB_NAME' AND TABLE_NAME='admins';" 2>/dev/null | tr -d '[:space:]')"
  if [ "$TABLE_EXISTS" = "1" ]; then
    ADMIN_EXISTS="$(run_mysql -N -e "SELECT COUNT(*) FROM $DB_NAME.admins WHERE admin_id='ADM45812';" 2>/dev/null | tr -d '[:space:]')"
    case "$ADMIN_EXISTS" in ''|*[!0-9]*) ADMIN_EXISTS=0 ;; esac
    if [ "$ADMIN_EXISTS" -ge 1 ]; then
      ok "Admin ADM45812 already exists - nothing to seed."
    elif run_mysql "$DB_NAME" -e "source $SEED_FILE"; then
      ok "Seeded admin: login ID ADM45812 / password admin (change it outside local dev)."
    else
      warn "Admin seed failed - see errors above."
    fi
  else
    warn "Table admins does not exist yet. 3 steps: (1) start Tomcat once so ReflectionManager creates tables; (2) re-run ./scripts/setup.sh --seed-admin; (3) log in at adminlogin.jsp."
  fi
elif [ "$WANT_SEED" = 1 ]; then
  warn "Skipping admin seed (MySQL client/port unavailable)."
fi

# ---------------------------------------------------------------- Tomcat + summary
echo; echo "--- 7. Start the app ---"
CATALINA="${CATALINA_HOME:-}"
if [ -z "$CATALINA" ]; then
  for cand in "$HOME/apache-tomcat-9.0" "/opt/homebrew/opt/tomcat@9" "/usr/local/opt/tomcat@9" "/opt/tomcat"; do
    if [ -d "$cand" ]; then CATALINA="$cand"; break; fi
  done
fi
if [ -n "$CATALINA" ] && [ -d "$CATALINA" ]; then
  ok "Tomcat detected: $CATALINA"
  info "Deploy:  cp target/insuranceMavenJerseyServer1.war $CATALINA/webapps/"
  info "Start:   $CATALINA/bin/startup.sh"
elif [ "$DRY_RUN" != 1 ]; then
  info "Tomcat not detected via CATALINA_HOME. Easiest path: in Eclipse use"
  info "Run As > Run on Server > Apache Tomcat v9.0 (watch the console for"
  info "'customers/policies/admins table created' from ReflectionManager)."
  info "Standalone Tomcat: https://tomcat.apache.org/download-90.cgi - then set CATALINA_HOME."
fi
if [ ! -f "$REPO_ROOT/target/insuranceMavenJerseyServer1.war" ]; then
  info "No WAR built yet - Eclipse \"Run on Server\" deploys automatically; for CLI: mvn clean package."
fi

echo; echo "=== Ready ==="
echo "Open: http://localhost:8080/insuranceMavenJerseyServer1/customer.jsp"
echo "Admin login (after seeding): http://localhost:8080/insuranceMavenJerseyServer1/adminlogin.jsp  (ADM45812 / admin)"
echo "Customers self-register via the Login/Register UI."
[ "$DRY_RUN" = 1 ] && echo "(Dry-run - nothing was changed.)"
exit 0
