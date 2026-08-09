-- ============================================================
--  RACKZ DEVELOPMENTS - RACKZ BANKING
--  Advanced Banking NUI | OX Target + OX Inventory Native
--  Watermarked by Rackz Developments
-- ============================================================
fx_version 'cerulean'
game 'gta5'
lua54 'yes'
author 'Rackz Developments'
description 'Rackz Banking - Watermarked by Rackz Developments'
version '1.0.0'

shared_scripts { '@ox_lib/init.lua' }

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua'
}

client_scripts {
    'client/main.lua'
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/css/style.css',
    'html/js/app.js'
}

dependencies {
    'rackz_core',
    'ox_lib',
    'ox_target'
}
