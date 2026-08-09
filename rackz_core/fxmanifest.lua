-- ============================================================
--  RACKZ DEVELOPMENTS - RACKZ CORE
--  Advanced Framework for FiveM | Watermarked by Rackz Developments
--  Version: 1.0.0 | Author: Rackz Developments
--  Description: Advanced ESX-Like but 100% Custom Framework
--  Dependencies: oxmysql, ox_lib, ox_inventory, ox_target, es_extended NO LONGER REQUIRED
--  Database: rackz_framework (HeidiSQL)
--  DO NOT REMOVE WATERMARK
-- ============================================================
fx_version 'cerulean'
game 'gta5'
lua54 'yes'
author 'Rackz Developments'
description 'Rackz Core - Advanced FiveM Framework - Watermarked by Rackz Developments'
version '1.0.0'

shared_scripts {
    '@ox_lib/init.lua',
    'shared/config.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/modules/database.lua',
    'server/modules/callback.lua',
    'server/classes/player.lua',
    'server/main.lua'
}

client_scripts {
    'client/modules/callback.lua',
    'client/main.lua'
}

dependencies {
    'oxmysql',
    'ox_lib',
    'ox_inventory',
    'ox_target'
}

escrow_ignore {
    'shared/config.lua',
    'server/classes/player.lua'
}
