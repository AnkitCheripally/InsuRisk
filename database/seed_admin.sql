-- InsuRisk seed — deliberately NO CREATE TABLE statements.
-- Tables (customers, policies, admins, purchases) are auto-created at
-- Tomcat startup by the Java Reflection engine
-- (AppStartupListener -> DatabaseManager.createTables -> ReflectionManager,
-- reading @ClassMetadata / @Column on Customer, InsurancePolicy, Admin).

-- Step 1: Create the (empty) database BEFORE first Tomcat startup
CREATE DATABASE IF NOT EXISTS insurance_db;
USE insurance_db;

-- Step 2: Start Apache Tomcat v9.0 from Eclipse so ReflectionManager
-- automatically creates `customers`, `policies`, and `admins` tables.
-- (Verify in the Eclipse console: "<table> table created" lines.)

-- Step 3: Insert initial Admin account (username: admin, password: admin [Base64])
-- Admin login uses Admin ID ADM45812 + password "admin".
INSERT IGNORE INTO admins (admin_id, username, password)
VALUES ('ADM45812', 'admin', 'YWRtaW4=');
