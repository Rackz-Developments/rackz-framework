# RACKZ DEVELOPMENTS — ADVANCED FRAMEWORK v1.1.0
### Watermarked by Rackz Developments | ESX Alternative | 100% Custom | OX Native

> **Not ESX. More Advanced. Same Familiarity.**  
> Built from scratch for FiveM with HeidiSQL, `ox_inventory` & `ox_target` native. Crash-proof multicharacter + identity + **illenium-appearance clothing + banking + garage**.

---

## 📦 What's Included — v1.1.0 FULL PACK

```
/Rackz-Framework
├── sql/database.sql                 # HeidiSQL import (rackz_framework DB) — CORE + NEW TABLES
├── rackz_core/                      # CORE FRAMEWORK (replaces ESX)
│   ├── shared/config.lua
│   ├── server/classes/player.lua    # Advanced Player Object
│   ├── server/main.lua
│   └── client/main.lua
├── rackz_identity/                  # CRASH-PROOF IDENTITY NUI
│   └── html/ (glassmorphism UI)
├── rackz_multicharacter/            # ADVANCED CHARACTER SELECT (5 slots, cinematic UI)
├── rackz_clothing/                  # ★ NEW — ILLENIUM-APPEARANCE BRIDGE + OX Target
│   ├── config/config.lua            # Shops: Binco, Suburban, Ponsonbys, Barber
│   ├── server/main.lua              # Save skin → rackz_characters.skin + rackz_outfits
│   └── client/main.lua              # OX Target zones + /clothing /barber /outfits
├── rackz_banking/                   # ★ NEW — ADVANCED BANKING NUI + OX Target
│   ├── server/main.lua              # deposit/withdraw/transfer + rackz_banking_transactions
│   ├── client/main.lua              # ATMs + Banks blips + ox_target
│   └── html/ (banking NUI - deposit/withdraw/transfer/search)
└── rackz_garage/                    # ★ NEW — ADVANCED GARAGE + OX Target
    ├── server/main.lua              # rackz_vehicles + impound $750 + /givecar
    └── client/main.lua              # OX Target garages + ox_lib menu + store/spawn
```

**Watermark:** Every file header & UI is watermarked `Rackz Developments` — **do not remove**.

---

## ✨ Why It's More Advanced Than ESX

| Feature | ESX | **Rackz Framework** |
|---------|-----|---------------------|
| **Database** | `users` / `characters` mixed | **HeidiSQL `rackz_users` + `rackz_characters` + `rackz_vehicles` + `rackz_outfits` + `rackz_banking_transactions` + `rackz_garages`** |
| **Inventory** | `esx_addoninventory` | **100% `ox_inventory` native** |
| **Target** | markers | **100% `ox_target` native** |
| **Clothing** | `esx_skin`/`skinchanger` (buggy) | **`illenium-appearance` bridge, saved to HeidiSQL `skin` JSON, outfits DB** |
| **Banking** | `esx_society` | **NUI banking, deposit/withdraw/transfer (online/offline), transaction history** |
| **Garage** | `esx_vehicleshop` | **OX Target garages, DB-driven garages, impound $750, states 0/1/2** |
| **Multichar** | buggy | **RoutingBucket isolated, cinematic, no crash** |
| **Money** | `accounts` | **`bank / money / black_money / crypto` + ox cash sync** |

---

## 🛠️ Installation — HeidiSQL (RE-IMPORT NEEDED FOR v1.1.0)

### 1. Import Database
1. Open **HeidiSQL** → Connect
2. `File → Run SQL file...` → select `sql/database.sql`
3. Creates `rackz_framework` DB — now includes `rackz_outfits`, `rackz_banking_transactions`, `rackz_garages`
4. **Already have v1.0?** Re-run file (it `DROP`s + recreates new tables only, keeps `rackz_users`/`rackz_characters` but wipes — **backup first!**). Or run just the new tables section at bottom.

### 2. Dependencies (REQUIRED in server.cfg **before** Rackz)
```
ensure oxmysql
ensure ox_lib
ensure ox_inventory
ensure ox_target
ensure illenium-appearance
```

### 3. server.cfg — FULL PACK ORDER
```cfg
# Rackz Developments - Advanced Framework v1.1.0
ensure rackz_core
ensure rackz_identity
ensure rackz_multicharacter
ensure rackz_clothing
ensure rackz_banking
ensure rackz_garage
```
Disable `es_extended`, `esx_multicharacter`, `esx_identity`, `esx_skin`.

### 4. Restart & Test
```
ensure rackz_core
refresh
```
Join → Multichar → Identity → Spawn → Test:
- `/clothing` / walk to Binco (ox_target) → illenium UI → save
- `/bank` / walk to ATM (ox_target) → NUI → deposit/withdraw/transfer
- Walk to Pillbox Garage (blip) → ox_target → Open Garage → `/givecar` to test

---

## 👕 rackz_clothing — illenium-appearance

**Config:** `rackz_clothing/config/config.lua` — add shops, set `Price`, blip.
**Features:**
- OX Target BoxZones at Binco/Suburban/Ponsonbys/Barber
- `/clothing` (full), `/barber` (head only), `/outfits` (save/load/delete via `rackz_outfits` DB)
- Saves to `rackz_characters.skin` (HeidiSQL longtext JSON) — loaded on `rackz:playerLoaded`
- Admin: `/skinadmin [id]` opens customization for target
- If `illenium-appearance` not started, warns safely (no crash)

Exports:
```lua
exports['illenium-appearance']:getPedAppearance(cache.ped)
exports['illenium-appearance']:setPedAppearance(cache.ped, appearance)
```

---

## 🏦 rackz_banking — Advanced NUI

**Blips + OX Target:** 3 Banks + 5 ATMs auto-created.
**NUI:** Bank/Cash/Black Money cards, Deposit/Withdraw/Transfer, Recent 20 transactions.
**Server:**
- `deposit` / `withdraw` moves `money` ↔ `bank` via `xPlayer.addMoney/removeMoney` + logs `rackz_banking_transactions`
- `transfer` supports **CitizenID** (`RACKZ123456JD`) OR **Server ID** (`1`), works **online & offline** (offline → direct `UPDATE rackz_characters SET bank`)
- `searchPlayer` for autocomplete (firstname/lastname/citizenid)
- Paycheck event: `TriggerServerEvent('rackz_banking:paycheck')` → reads `rackz_job_grades.salary`
**Client command:** `/bank` opens NUI, ESC closes, `ox_lib:notify` feedback.

---

## 🚗 rackz_garage — Advanced

**DB:** `rackz_vehicles` (`state` 1=in garage, 0=out, 2=impounded), `rackz_garages` (DB-driven — add garages via HeidiSQL without code).
**Seed garages:** Pillbox, Legion, Police (job), Impound.
**Features:**
- OX Target at each garage: `Open Garage` (ox_lib menu) + `Store Vehicle` (nearby check)
- `/givecar [id] [model]` → generates unique plate `RACKZ###`, inserts to DB
- Impound fee **$750** (bank → money fallback) + transaction log
- Spawn finds free `spawn_coords` (JSON array), checks `IsAnyVehicleNearPoint`, applies `lib.getVehicleProperties`/`setVehicleProperties`, restores `fuel/engine/body`
- Store grabs `lib.getVehicleProperties`, saves to DB, deletes entity
- Commands: `/garage` (nearest), `/impound [plate]` (admin), impound via `TriggerServerEvent('rackz_garage:impoundVehicle', plate)` for police

Add garage via HeidiSQL:
```sql
INSERT INTO rackz_garages (name,label,coords,spawn_coords,type,blip) VALUES
('mirror','Mirror Park','{"x":1037.0,"y":-763.0,"z":57.9}','[{"x":1040.0,"y":-760.0,"z":57.0,"w":0.0}]','public',357);
```

---

## 🧠 Developer API (unchanged, plus new)

### Core Player
```lua
local xPlayer = exports.rackz_core:GetPlayerFromId(source)
xPlayer.getName() -- "John Doe"
xPlayer.getCitizenId() -- "RACKZ123456JD"
xPlayer.getAccount('bank') -- 7500
xPlayer.addMoney('bank', 500)
xPlayer.removeMoney('money', 100)
xPlayer.setJob('police', 2)
xPlayer.addItem('bread', 2)
```

### Clothing
```lua
TriggerEvent('rackz_clothing:openCustomization', nil, false) -- or 'barber'
-- Outfits via DB rackz_outfits
```

### Banking
```lua
TriggerServerEvent('rackz_banking:deposit', 500)
TriggerServerEvent('rackz_banking:transfer', 'RACKZ123456JD', 1000, 'Rent')
```

### Garage
```lua
TriggerServerEvent('rackz_garage:spawnVehicle', vehicleId, 'pillbox')
TriggerServerEvent('rackz_garage:storeVehicle', plate, props, fuel, engine, body, 'pillbox')
```

---

## 🔐 HeidiSQL Notes — v1.1.0
- New tables: `rackz_outfits`, `rackz_banking_transactions`, `rackz_garages`
- `rackz_vehicles` now has `state`, `parking`, `garage` FK-friendly
- Import error? `SET FOREIGN_KEY_CHECKS=0;` before, `1` after
- Compatible MySQL 8.0+, MariaDB 10.4+, HeidiSQL 12+

---

## 🎨 Customization
- **Spawn:** `rackz_core/shared/config.lua` `Config.DefaultSpawn`
- **Garages:** HeidiSQL `rackz_garages` — no restart needed? restart `rackz_garage`
- **Banks/ATMs:** `rackz_banking/client/main.lua` `Banks`/`ATMs` tables
- **Clothing Shops:** `rackz_clothing/config/config.lua` `Config.Clothing.Shops`

---

## 🛡️ Crash-Proof Guarantees
- RoutingBucket isolate, model timeout 5s, NUI focus release, ox_target no markers

---

## 📄 License & Watermark
**Watermarked by Rackz Developments — All Rights Reserved**

---

## 📥 Download
Zip: `Rackz-Framework.zip` in workspace root — drag to `resources/` and ensure in `server.cfg`.

You're ready — ESX-free, OX-native, HeidiSQL, illenium. Enjoy **Rackz Advanced Framework v1.1.0**!
