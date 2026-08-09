# HeidiSQL Import — Step by Step (Rackz Developments)

1. Open **HeidiSQL** → Session Manager → Connect (root / localhost)
2. Right-click your server → **Create new → Database** → name: `rackz_framework` (collation `utf8mb4_general_ci`) — OR skip if you want to use existing DB (edit SQL file first)
3. Click `rackz_framework` DB on left
4. Menu: **File → Run SQL file...**
5. Select `/sql/database.sql` from this pack
6. Press **F9** or click blue play ▶
7. Verify: you should see tables: `rackz_users`, `rackz_characters`, `rackz_jobs`, `rackz_job_grades`, `rackz_vehicles`

**Error 1215 Cannot add foreign key?**
Run this BEFORE import in Query tab:
```sql
SET FOREIGN_KEY_CHECKS=0;
```
Then after import:
```sql
SET FOREIGN_KEY_CHECKS=1;
```

**Want to use existing DB (e.g. `essentialmode`)?**
Open `database.sql` in Notepad → delete these 2 lines at top:
```sql
CREATE DATABASE IF NOT EXISTS `rackz_framework` ...
USE `rackz_framework`;
```

Do not edit table names — Rackz Core expects exact `rackz_` prefix.

Watermarked by Rackz Developments
