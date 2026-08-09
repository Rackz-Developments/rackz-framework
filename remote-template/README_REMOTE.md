# RACKZ DEVELOPMENTS - REMOTE URL TEMPLATE v1.1.0
Watermarked by Rackz Developments

## Live Remote URLs (this workspace session)
Sandbox: ixggncw4m5d2zyhhzpzr0
Base: https://8000-ixggncw4m5d2zyhhzpzr0.e2b.app

### Direct Files
- Framework Zip: https://8000-ixggncw4m5d2zyhhzpzr0.e2b.app/Rackz-Framework.zip
- Linux Installer: https://8000-ixggncw4m5d2zyhhzpzr0.e2b.app/remote-template/install.sh
- Windows Installer: https://8000-ixggncw4m5d2zyhhzpzr0.e2b.app/remote-template/install.ps1
- txAdmin Recipe: https://8000-ixggncw4m5d2zyhhzpzr0.e2b.app/remote-template/txAdmin-recipe.yaml
- server.cfg Template: https://8000-ixggncw4m5d2zyhhzpzr0.e2b.app/remote-template/server.cfg.template
- Download Page: https://8000-ixggncw4m5d2zyhhzpzr0.e2b.app/RACKZ_DOWNLOAD.html

### One-Line Install (Linux VPS)
```bash
curl -sL https://8000-ixggncw4m5d2zyhhzpzr0.e2b.app/remote-template/install.sh | bash -s -- /home/fivem/server
# or with custom remote
REMOTE_ZIP_URL=https://your-domain.com/Rackz-Framework.zip bash install.sh /path/to/server
```

### Windows (PowerShell Admin)
```powershell
irm https://8000-ixggncw4m5d2zyhhzpzr0.e2b.app/remote-template/install.ps1 | iex
# with path:
& ([scriptblock]::Create((irm https://8000-ixggncw4m5d2zyhhzpzr0.e2b.app/remote-template/install.ps1))) -ServerPath "C:\fivem-server"
```

### txAdmin
1. txAdmin -> Settings -> Recipe Deployer -> Import recipe URL:
   https://8000-ixggncw4m5d2zyhhzpzr0.e2b.app/remote-template/txAdmin-recipe.yaml
2. Set mysql_connection_string
3. Deploy -> then import sql/database.sql via HeidiSQL

### Permanent Hosting (GitHub)
Upload Rackz-Framework.zip to GitHub Releases, then set:
REMOTE_ZIP_URL=https://github.com/YourUser/rackz-framework/releases/latest/download/Rackz-Framework.zip

Then your permanent one-liner is:
curl -sL https://raw.githubusercontent.com/YourUser/rackz-framework/main/remote-template/install.sh | bash

