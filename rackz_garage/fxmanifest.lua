-- ============================================================
--  RACKZ DEVELOPMENTS - RACKZ GARAGE
--  Advanced Garage | OX Target + OX Lib | HeidiSQL
--  Watermarked by Rackz Developments
-- ============================================================
fx_version 'cerulean'
game 'gta5'
lua54 'yes'
author 'Rackz Developments'
description 'Rackz Garage - Advanced Garage System - Watermarked by Rackz Developments'
version '1.0.0'

shared_scripts {
    '@ox_lib/init.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua'
}

client_scripts {
    'client/main.lua'
}

dependencies {
    'rackz_core',
    'ox_lib',
    'ox_target',
    'ox_inventory'
}
