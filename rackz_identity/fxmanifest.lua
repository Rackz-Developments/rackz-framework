-- ============================================================
--  RACKZ DEVELOPMENTS - RACKZ IDENTITY
--  Custom Identity Script | Crash-Proof | NUI
--  Watermarked by Rackz Developments
-- ============================================================
fx_version 'cerulean'
game 'gta5'
lua54 'yes'
author 'Rackz Developments'
description 'Rackz Identity - Crash Proof Custom Identity - Watermarked by Rackz Developments'
version '1.0.0'

shared_scripts { '@ox_lib/init.lua' }
server_scripts { '@oxmysql/lib/MySQL.lua', 'server/main.lua' }
client_scripts { 'client/main.lua' }

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/script.js'
}

dependencies { 'rackz_core', 'ox_lib' }
