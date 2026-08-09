#!/bin/bash
# ============================================================
#  RACKZ DEVELOPMENTS - REMOTE INSTALLER (Linux)
#  Watermarked by Rackz Developments | v1.1.0
#  Usage: curl -sL https://8000-ixggncw4m5d2zyhhzpzr0.e2b.app/install.sh | bash
#  Or: bash install.sh [server_path]
# ============================================================
set -e

# CONFIG - REMOTE URL TEMPLATE (change this to your hosted URL)
REMOTE_ZIP_URL="${REMOTE_ZIP_URL:-https://8000-ixggncw4m5d2zyhhzpzr0.e2b.app/Rackz-Framework.zip}"
# For GitHub: https://github.com/RackzDevelopments/rackz-framework/releases/latest/download/Rackz-Framework.zip

SERVER_PATH="${1:-./}"
RESOURCES_PATH="$SERVER_PATH/resources"

echo "=========================================="
echo " Rackz Developments - Framework Installer"
echo " Watermarked by Rackz Developments"
echo " Remote: $REMOTE_ZIP_URL"
echo " Target: $RESOURCES_PATH"
echo "=========================================="

if [ ! -d "$SERVER_PATH" ]; then
  echo "Error: Server path not found: $SERVER_PATH"
  exit 1
fi

mkdir -p "$RESOURCES_PATH"

echo "[1/4] Downloading Rackz Framework..."
TMP_ZIP="/tmp/Rackz-Framework.zip"
if command -v curl &> /dev/null; then
  curl -L -o "$TMP_ZIP" "$REMOTE_ZIP_URL"
elif command -v wget &> /dev/null; then
  wget -O "$TMP_ZIP" "$REMOTE_ZIP_URL"
else
  echo "Need curl or wget"
  exit 1
fi

echo "[2/4] Extracting..."
unzip -o "$TMP_ZIP" -d /tmp/rackz_extract > /dev/null
# Handle both cases: zip contains Rackz-Framework/ or rackz_* direct
if [ -d "/tmp/rackz_extract/Rackz-Framework" ]; then
  SRC="/tmp/rackz_extract/Rackz-Framework"
else
  SRC="/tmp/rackz_extract"
fi

for res in rackz_core rackz_identity rackz_multicharacter rackz_clothing rackz_banking rackz_garage; do
  if [ -d "$SRC/$res" ]; then
    echo "  -> Installing $res"
    rm -rf "$RESOURCES_PATH/$res"
    cp -r "$SRC/$res" "$RESOURCES_PATH/"
  fi
done
# Also copy sql + cfg
mkdir -p "$RESOURCES_PATH/Rackz-Framework"
cp "$SRC/sql/database.sql" "$RESOURCES_PATH/Rackz-Framework/" 2>/dev/null || true
cp "$SRC/server.cfg.example" "$RESOURCES_PATH/Rackz-Framework/" 2>/dev/null || true
cp "$SRC/README.md" "$RESOURCES_PATH/Rackz-Framework/" 2>/dev/null || true

echo "[3/4] Updating server.cfg..."
CFG="$SERVER_PATH/server.cfg"
if [ -f "$CFG" ]; then
  if grep -q "rackz_core" "$CFG"; then
    echo "  Already in server.cfg, skipping"
  else
    echo "" >> "$CFG"
    echo "# Rackz Developments - Advanced Framework v1.1.0 (REMOTE TEMPLATE)" >> "$CFG"
    echo "ensure oxmysql" >> "$CFG"
    echo "ensure ox_lib" >> "$CFG"
    echo "ensure ox_inventory" >> "$CFG"
    echo "ensure ox_target" >> "$CFG"
    echo "ensure illenium-appearance" >> "$CFG"
    echo "ensure rackz_core" >> "$CFG"
    echo "ensure rackz_identity" >> "$CFG"
    echo "ensure rackz_multicharacter" >> "$CFG"
    echo "ensure rackz_clothing" >> "$CFG"
    echo "ensure rackz_banking" >> "$CFG"
    echo "ensure rackz_garage" >> "$CFG"
    echo "  Added to server.cfg"
  fi
else
  echo "  server.cfg not found, created template at $SERVER_PATH/rackz_server.cfg.add"
  cat > "$SERVER_PATH/rackz_server.cfg.add" << 'CFGADD'
# Rackz Developments - Add these to your server.cfg
ensure oxmysql
ensure ox_lib
ensure ox_inventory
ensure ox_target
ensure illenium-appearance
ensure rackz_core
ensure rackz_identity
ensure rackz_multicharacter
ensure rackz_clothing
ensure rackz_banking
ensure rackz_garage
CFGADD
fi

echo "[4/4] Done!"
echo "=========================================="
echo " Next: Import sql/database.sql via HeidiSQL"
echo "   File is at: $RESOURCES_PATH/Rackz-Framework/sql/database.sql"
echo " Then restart: refresh + ensure rackz_core"
echo " Watermarked by Rackz Developments"
echo "=========================================="
rm -rf /tmp/rackz_extract "$TMP_ZIP"
