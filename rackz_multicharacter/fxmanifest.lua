-- ============================================================
--  RACKZ DEVELOPMENTS - RACKZ MULTICHARACTER
--  Advanced Character Select | OX Inventory & OX Target Ready
--  Watermarked by Rackz Developments
--  CRASH-PROOF | Routing Bucket Isolated | NUI 60fps
-- ============================================================
fx_version 'cerulean'
game 'gta5'
lua54 'yes'
author 'Rackz Developments'
description 'Rackz Multicharacter - Advanced Character Select - Watermarked by Rackz Developments'
version '1.0.0'

shared_scripts { '@ox_lib/init.lua' }
client_scripts { 'client/main.lua' }
server_scripts { 'server/main.lua' }

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/css/style.css',
    'html/js/app.js'
}

dependencies { 'rackz_core', 'rackz_identity' }
