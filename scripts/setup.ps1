<#
.SYNOPSIS
  InsuRisk one-command setup / preflight for Windows (PowerShell).
.DESCRIPTION
  Checks Java + Maven, verifies MySQL 8 is installed and listening on 3306,
  interactively creates the git-ignored src\main\resources\db.properties,
  creates the empty insurance_db database, and (optionally) seeds the first
  admin. It NEVER creates application tables: Apache Tomcat creates them on
  first startup via InsuRisk's Java Reflection engine (ReflectionManager).

  Safe to re-run: existing db.properties is kept, CREATE DATABASE uses
  IF NOT EXISTS, and the admin seed uses INSERT IGNORE.

.EXAMPLE
  .\scripts\setup.ps1                  # interactive setup
  .\scripts\setup.ps1 -SeedAdmin       # also seed the first admin if tables exist
  .\scripts\setup.ps1 -DryRun          # print what would happen, change nothing
.NOTES
  No administrator rights required. Password prompts are masked.
#>
[CmdletBinding()]
param(
    [switch]$SeedAdmin,
    [switch]$DryRun
)

$ErrorActionPreference = 'Continue'
$RepoRoot   = Split-Path -Parent $PSScriptRoot
$PropsPath  = Join-Path $RepoRoot 'src\main\resources\db.properties'
$Example    = Join-Path $RepoRoot 'src\main\resources\db.properties.example'
$SeedFile   = Join-Path $RepoRoot 'database\seed_admin.sql'
$DbName     = 'insurance_db'
$script:DbHost = 'localhost'; $script:DbPort = '3306'
$script:DbUser = 'root';      $script:DbPass = ''

function Ok   { param($Msg) Write-Host "[OK]   $Msg" -ForegroundColor Green }
function Warn { param($Msg) Write-Host "[WARN] $Msg" -ForegroundColor Yellow }
function Fail { param($Msg) Write-Host "[FAIL] $Msg" -ForegroundColor Red }
function Info { param($Msg) Write-Host "[INFO] $Msg" -ForegroundColor Cyan }

Write-Host ''
Write-Host '=== InsuRisk setup (Windows / PowerShell) ===' -ForegroundColor White
Write-Host "Repo: $RepoRoot"
if ($DryRun) { Warn 'Dry-run mode: nothing will be written or executed against MySQL.' }

# ---------------------------------------------------------------- Java (JDK 8+)
Write-Host "`n--- 1. Java ---"
# Resolve a WORKING java/javac: some machines have a broken Oracle "javapath"
# shim first on PATH (java exits with no output), so fall back to JAVA_HOME
# and standard JDK install locations.
function Resolve-Jdk {
    $names = @('java.exe', 'javac.exe')
    $dirs = @()
    if ($env:JAVA_HOME -and (Test-Path (Join-Path $env:JAVA_HOME 'bin'))) { $dirs += (Join-Path $env:JAVA_HOME 'bin') }
    $pathJava = Get-Command java -ErrorAction SilentlyContinue
    if ($pathJava) { $dirs += (Split-Path $pathJava.Source) }
    foreach ($base in @('C:\Program Files\Java', 'C:\Program Files\Eclipse Adoptium', 'C:\Program Files\Microsoft', 'C:\Program Files\Amazon Corretto')) {
        if (Test-Path $base) { Get-ChildItem $base -Directory -ErrorAction SilentlyContinue | ForEach-Object { $dirs += (Join-Path $_.FullName 'bin') } }
    }
    $resolved = @{}
    foreach ($name in $names) {
        foreach ($dir in $dirs) {
            $candidate = Join-Path $dir $name
            if ((Test-Path $candidate) -and (& $candidate -version 2>&1 | Select-Object -First 1)) { $resolved[$name] = $candidate; break }
        }
    }
    return $resolved
}
function Get-JavaMajor {
    param($VersionText)
    # Handles both modern ("17.0.x") and legacy Java 8 ("1.8.0_421") numbering.
    if ($VersionText -match 'version "(\d+)(?:\.(\d+))?') {
        if ([int]$Matches[1] -eq 1 -and $Matches[2]) { return [int]$Matches[2] }
        return [int]$Matches[1]
    }
    return 0
}
$javaOk = $false
$jdk = Resolve-Jdk
if ($jdk.ContainsKey('java.exe') -and $jdk.ContainsKey('javac.exe')) {
    $javaVer = (& $jdk['java.exe'] -version 2>&1 | Select-Object -First 1) -join ''
    $javacVer = (& $jdk['javac.exe'] -version 2>&1 | Select-Object -First 1) -join ''
    if ((Get-JavaMajor $javaVer) -ge 8) {
        Ok "java: $javaVer  ($($jdk['java.exe']))"
        Ok "javac: $javacVer"
        $javaOk = $true
    } else {
        Fail "Java 8 or newer is required (found: $javaVer)."
    }
} else { Fail 'No working java/javac found (checked PATH, JAVA_HOME, and standard JDK locations).' }
if (-not $javaOk) {
    Fail 'Install a JDK first (InsuRisk targets Java 8): https://adoptium.net/'
    Fail 'Then re-open PowerShell, verify with: java -version  &&  javac -version'
    exit 1
}

# ---------------------------------------------------------------- Maven (optional)
Write-Host "`n--- 2. Maven (optional for CLI builds) ---"
$mvn = Get-Command mvn -ErrorAction SilentlyContinue
if ($mvn) {
    $mvnVer = (& mvn -v 2>&1 | Select-Object -First 1) -join ''
    Ok "Maven found: $mvnVer"
    if ($DryRun) {
        Info 'Dry-run: would offer to run: mvn clean package -DskipTests'
    } elseif ((Read-Host 'Run "mvn clean package -DskipTests" now to verify the WAR builds? [y/N]') -match '^[Yy]') {
        & mvn -B -f (Join-Path $RepoRoot 'pom.xml') clean package -DskipTests
        if ($LASTEXITCODE -eq 0) { Ok 'WAR built: target\insuranceMavenJerseyServer1.war' }
        else { Fail 'Maven build failed - see errors above (Eclipse import may still work).' }
    }
} else {
    Info 'Maven not found on PATH - that is OK. You can skip the CLI build and import'
    Info 'the project in Eclipse instead (File > Import > Maven > Existing Maven'
    Info 'Projects); Eclipse bundles Maven (m2e). Install guide: https://maven.apache.org/install.html'
}

# ---------------------------------------------------------------- MySQL 8 + port 3306
Write-Host "`n--- 3. MySQL 8 ---"
$mysqlCmd = Get-Command mysql -ErrorAction SilentlyContinue
$portOpen = $false
try {
    $portOpen = [bool](Get-NetTCPConnection -LocalPort 3306 -State Listen -ErrorAction SilentlyContinue)
    if (-not $portOpen) { $portOpen = Test-NetConnection -ComputerName 127.0.0.1 -Port 3306 -InformationLevel Quiet -WarningAction SilentlyContinue }
} catch { }
if ($mysqlCmd) {
    $myVer = (& mysql --version 2>&1 | Select-Object -First 1) -join ''
    Ok "mysql client: $myVer"
} else {
    Warn 'mysql CLI client not found on PATH (install MySQL 8: https://dev.mysql.com/downloads/mysql/).'
}
if ($portOpen) { Ok 'Something is listening on port 3306 (MySQL is likely running).' }
else {
    Fail 'Port 3306 is not listening - MySQL 8 does not appear to be running.'
    Info 'Install/start it: https://dev.mysql.com/downloads/mysql/ then start the MySQL80 service.'
    Info 'Continuing: you can still write db.properties now and create the database later.'
}

# ---------------------------------------------------------------- db.properties
Write-Host "`n--- 4. Database configuration (db.properties) ---"
if (Test-Path $PropsPath) {
    Ok 'db.properties already exists - keeping it (delete it and re-run to reconfigure).'
} elseif ($DryRun) {
    Info "Dry-run: would copy db.properties.example -> db.properties and prompt for host/port/user/password."
} else {
    Copy-Item $Example $PropsPath
    $enteredHost = Read-Host "MySQL host [default: localhost]"
    $enteredPort = Read-Host "MySQL port [default: 3306]"
    $enteredUser = Read-Host "MySQL username [default: root]"
    $securePass  = Read-Host 'MySQL password (masked)' -AsSecureString
    if ($enteredHost) { $script:DbHost = $enteredHost.Trim() }
    if ($enteredPort) { $script:DbPort = $enteredPort.Trim() }
    if ($enteredUser) { $script:DbUser = $enteredUser.Trim() }
    $script:DbPass = [System.Net.NetworkCredential]::new('', $securePass).Password
    @(
        '# LOCAL ONLY - git-ignored, never commit. Generated by scripts\setup.ps1.'
        "db.url=jdbc:mysql://${script:DbHost}:${script:DbPort}/$DbName"
        "db.username=$($script:DbUser)"
        "db.password=$($script:DbPass)"
    ) | Set-Content -Path $PropsPath -Encoding ASCII
    Ok "Wrote $PropsPath (db.url=jdbc:mysql://${script:DbHost}:${script:DbPort}/$DbName, user=$($script:DbUser))"
    Info 'This file is listed in .gitignore - double-check before any commit.'
}
# If db.properties already existed, read host/port/user back for the MySQL steps.
if ((Test-Path $PropsPath) -and -not $script:DbPass) {
    Get-Content $PropsPath | ForEach-Object {
        if ($_ -match '^db\.url=jdbc:mysql://([^:/]+):(\d+)/') { $script:DbHost = $Matches[1]; $script:DbPort = $Matches[2] }
        if ($_ -match '^db\.username=(.+)$') { $script:DbUser = $Matches[1].Trim() }
        if ($_ -match '^db\.password=(.*)$') { $script:DbPass = $Matches[1].Trim() }
    }
}

# ---------------------------------------------------------------- Create database
Write-Host "`n--- 5. Create $DbName database ---"
Write-Host 'NOTE: Apache Tomcat will automatically create all tables using InsuRisk''s Java Reflection engine on first startup.'
if (-not $mysqlCmd -or -not $portOpen) {
    Warn 'Skipping database creation (MySQL client/port unavailable). Run CREATE DATABASE IF NOT EXISTS insurance_db; in MySQL Workbench later.'
} elseif ($DryRun) {
    Info "Dry-run: would run CREATE DATABASE IF NOT EXISTS $DbName; via mysql CLI."
} else {
    $env:MYSQL_PWD = $script:DbPass
    try {
        & mysql -h $script:DbHost -P $script:DbPort -u $script:DbUser -e "CREATE DATABASE IF NOT EXISTS $DbName;"
        if ($LASTEXITCODE -eq 0) { Ok "Database '$DbName' exists." }
        else { Fail 'Could not create the database - check host/port/username/password in db.properties.' }
    } finally { Remove-Item Env:MYSQL_PWD -ErrorAction SilentlyContinue }
}

# ---------------------------------------------------------------- Optional admin seed
Write-Host "`n--- 6. Admin seed (optional) ---"
$wantSeed = $SeedAdmin
if (-not $SeedAdmin -and -not $DryRun) {
    $wantSeed = (Read-Host 'Seed the first admin now (admin / admin)? Only works AFTER Tomcat has created the tables [y/N]') -match '^[Yy]'
}
if ($DryRun) {
    Info 'Dry-run: would check for the admins table, then run database\seed_admin.sql (INSERT IGNORE).'
} elseif ($wantSeed -and $mysqlCmd -and $portOpen) {
    $env:MYSQL_PWD = $script:DbPass
    try {
        $tableExists = (& mysql -h $script:DbHost -P $script:DbPort -u $script:DbUser -N -e "SELECT COUNT(*) FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_SCHEMA='$DbName' AND TABLE_NAME='admins';") -join ''
        if ($tableExists.Trim() -eq '1') {
            $adminExists = (& mysql -h $script:DbHost -P $script:DbPort -u $script:DbUser -N -e "SELECT COUNT(*) FROM $DbName.admins WHERE admin_id='ADM45812';") -join ''
            if ($adminExists.Trim() -ge '1') { Ok 'Admin ADM45812 already exists - nothing to seed.' }
            else {
                & mysql -h $script:DbHost -P $script:DbPort -u $script:DbUser $DbName -e "source $SeedFile"
                if ($LASTEXITCODE -eq 0) { Ok 'Seeded admin: login ID ADM45812 / password admin (change it outside local dev).' }
                else { Warn 'Admin seed failed - see errors above.' }
            }
        } else {
            Warn 'Table admins does not exist yet. 3 steps: (1) start Tomcat once so ReflectionManager creates tables; (2) re-run .\scripts\setup.ps1 -SeedAdmin; (3) log in at adminlogin.jsp.'
        }
    } finally { Remove-Item Env:MYSQL_PWD -ErrorAction SilentlyContinue }
} elseif ($wantSeed) {
    Warn 'Skipping admin seed (MySQL client/port unavailable).'
}

# ---------------------------------------------------------------- Tomcat + summary
Write-Host "`n--- 7. Start the app ---"
$catalina = $env:CATALINA_HOME
if (-not $catalina) {
    foreach ($candidate in @('C:\Program Files\Apache Software Foundation\Tomcat 9.0', 'C:\apache-tomcat-9.0', "$env:USERPROFILE\apache-tomcat-9.0")) {
        if (Test-Path $candidate) { $catalina = $candidate; break }
    }
}
if ($catalina -and (Test-Path $catalina)) {
    Ok "Tomcat detected: $catalina"
    Info "Deploy:  copy target\insuranceMavenJerseyServer1.war  ->  $catalina\webapps\"
    Info "Start:   $catalina\bin\startup.bat"
} elseif (-not $DryRun) {
    Info 'Tomcat not detected via CATALINA_HOME. Easiest path: in Eclipse use'
    Info 'Run As > Run on Server > Apache Tomcat v9.0 (watch the console for'
    Info '"customers/policies/admins table created" from ReflectionManager).'
    Info 'Standalone Tomcat: https://tomcat.apache.org/download-90.cgi - then set CATALINA_HOME.'
}
if (-not (Test-Path (Join-Path $RepoRoot 'target\insuranceMavenJerseyServer1.war'))) {
    Info 'No WAR built yet - Eclipse "Run on Server" deploys automatically; for CLI: mvn clean package.'
}

Write-Host ''
Write-Host '=== Ready ===' -ForegroundColor White
Write-Host 'Open: http://localhost:8080/insuranceMavenJerseyServer1/customer.jsp'
Write-Host 'Admin login (after seeding): http://localhost:8080/insuranceMavenJerseyServer1/adminlogin.jsp  (ADM45812 / admin)'
Write-Host 'Customers self-register via the Login/Register UI.'
if ($DryRun) { Write-Host '(Dry-run - nothing was changed.)' }
