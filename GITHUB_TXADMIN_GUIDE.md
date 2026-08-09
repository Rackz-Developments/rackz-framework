# RACKZ DEVELOPMENTS — GitHub Remote URL Template for TxAdmin
Watermarked by Rackz Developments | v1.1.0

This is the **TxAdmin Remote URL Template that uses a GitHub link** — exactly what TxAdmin expects.

## What TxAdmin Wants

TxAdmin → Recipe Deployer → **Import recipe via URL** → You paste a **raw GitHub URL** like:
```
https://raw.githubusercontent.com/Rackz-Developments/rackz-framework/main/txAdmin-recipe.yaml
```
TxAdmin fetches that YAML, then runs the `tasks` inside (downloads, unzips, writes server.cfg).

## Your Current Recipe (already in pack)

File: `txAdmin-recipe.yaml` (root of pack)

It does:
1. `download_github` for oxmysql, ox_lib, ox_inventory, ox_target, illenium-appearance
2. `download_file` from **GitHub Releases** for your framework:
   ```
   https://github.com/Rackz-Developments/rackz-framework/releases/latest/download/Rackz-Framework.zip
   ```
3. `unzip` + `move` into `resources/rackz_*`
4. `write_file` server.cfg with your `mysql_connection_string`
5. Shows HeidiSQL next step

## How to Make YOUR GitHub Link (3 mins)

You have 2 files ready. You need to push them to YOUR GitHub to get a raw link.

### Option A — Quick (use current zip as your repo):

1. **Create GitHub repo**
   - Go to https://github.com/new
   - Repository name: `rackz-framework`
   - Visibility: Public (required for raw link to work without token)
   - Click Create repository

2. **Push this pack to GitHub** (in your FiveM server folder or local PC):

   ```bash
   # In the folder where you unzipped Rackz-Framework.zip (local PC):
   cd Rackz-Framework
   git init
   git add .
   git commit -m "Rackz Framework v1.1.0 - Rackz Developments"
   git branch -M main
   git remote add origin https://github.com/Rackz-Developments/rackz-framework.git
   git push -u origin main
   ```

   Or if you have the whole pack on desktop:
   ```bash
   cd /path/to/Rackz-Framework
   git init
   # ... same as above
   ```

3. **Create Release for the zip** (so txAdmin can download it):

   - Go to your new repo → `Releases` (right sidebar) → `Draft a new release`
   - Tag: `v1.1.0` → Title: `Rackz Framework v1.1.0`
   - Upload file: `Rackz-Framework.zip` (the zip in your workspace, 69KB)
   - Click `Publish release`
   - GitHub will create this URL automatically:
     ```
     https://github.com/Rackz-Developments/rackz-framework/releases/latest/download/Rackz-Framework.zip
     ```

4. **Edit the recipe to point to YOUR zip** (one line):

   Open `txAdmin-recipe.yaml` in GitHub (click pencil icon), change line:
   ```yaml
   url: https://github.com/Rackz-Developments/rackz-framework/releases/latest/download/Rackz-Framework.zip
   ```
   To:
   ```yaml
   url: https://github.com/Rackz-Developments/rackz-framework/releases/latest/download/Rackz-Framework.zip
   ```
   Commit directly to main.

5. **Get your TxAdmin Remote URL** (the one TxAdmin asks for):

   ```
   https://raw.githubusercontent.com/Rackz-Developments/rackz-framework/main/txAdmin-recipe.yaml
   ```
   Replace `Rackz-Developments` with your GitHub username.

   Test it opens in browser — you should see the YAML.

6. **Use in TxAdmin:**

   - txAdmin Panel → `System` → `Recipe Deployer` (or `Deploy` → `Create Custom Recipe` → `Import from URL`)
   - Paste:
     ```
     https://raw.githubusercontent.com/Rackz-Developments/rackz-framework/main/txAdmin-recipe.yaml
     ```
   - TxAdmin will show `Rackz Advanced Framework v1.1.0` → Set `mysql_connection_string` (HeidiSQL) → Deploy

   Done! Then in HeidiSQL import `resources/Rackz-Framework/sql/database.sql` (F9).

### Option B — Use Rackz-Developments placeholder (if you fork):

Fork this repo if we host it under Rackz-Developments, then your fork's raw URL works immediately without editing.

## Verify Your URL Works

Paste your raw URL in browser:
```
https://raw.githubusercontent.com/Rackz-Developments/rackz-framework/main/txAdmin-recipe.yaml
```
You must see YAML, not 404. If 404: repo not public, branch not `main`, or file not committed.

## Why GitHub Releases for zip?

TxAdmin `download_file` needs a direct zip link. `raw.githubusercontent.com` has 100MB limit but Releases is better for zips. You could also use raw for zip:
```
https://raw.githubusercontent.com/Rackz-Developments/rackz-framework/main/Rackz-Framework.zip
```
But Releases `.../releases/latest/download/Rackz-Framework.zip` is cleaner for versioning.

We included both: recipe defaults to Releases. Change to raw if you prefer to just commit the zip to repo (not recommended for large files but 69KB is fine).

## Template Link to Share

To let others deploy with one click (GitHub Template button):

```
https://github.com/Rackz-Developments/rackz-framework/generate
```
Or share the TxAdmin URL directly:
```
txAdmin -> Recipe Deployer -> URL: https://raw.githubusercontent.com/Rackz-Developments/rackz-framework/main/txAdmin-recipe.yaml
```

## Need Help?

- If txAdmin says `download_file failed`: you forgot to create Release or URL is private
- If HeidiSQL error: run `SET FOREIGN_KEY_CHECKS=0;` before import
- Watermarked by Rackz Developments — Do not remove from txAdmin-recipe.yaml

