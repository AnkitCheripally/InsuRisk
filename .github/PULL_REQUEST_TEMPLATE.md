## Summary

<!-- What does this PR change, and why? Link related issues. -->

## Type of change

- [ ] `feature/<name>` — new functionality
- [ ] `fix/<name>` — bug fix
- [ ] `docs/<name>` — documentation only
- [ ] `refactor:` / `chore:` / `test:`

## Testing (Eclipse + Tomcat 9 + MySQL 8)

- [ ] `mvn clean package` (JDK 8) succeeds
- [ ] App starts on Tomcat; console shows ReflectionManager table creation
      (`customers`/`policies`/`admins`/`purchases`)
- [ ] Admin login works (`ADM45812` / seeded password)
- [ ] Customer register → login → buy policy → view my policy works
- [ ] Existing flows not used above were checked manually: <!-- list -->

## Security checklist

- [ ] No secrets committed (`db.properties`, `.env`, passwords, tokens, personal emails/phone numbers)
- [ ] No local absolute paths (`C:\Users\…`, `D:\…`) introduced
- [ ] No manual `CREATE TABLE` / `schema.sql` — schema still owned by the Reflection engine
- [ ] New SQL uses `PreparedStatement` parameters only
