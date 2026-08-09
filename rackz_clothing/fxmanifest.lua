-- ============================================================
--  RACKZ DEVELOPMENTS - RACKZ CLOTHING
--  Illenium-Appearance Bridge | OX Target Native | Watermarked
--  Version 1.0.0
-- ============================================================
fx_version 'cerulean'
game 'gta5'
lua54 'yes'
author 'Rackz Developments'
description 'Rackz Clothing - illenium-appearance bridge - Watermarked by Rackz Developments'
version '1.0.0'

shared_scripts {
    '@ox_lib/init.lua',
    'config/config.lua'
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
    'illenium-appearance'
}

escrow_ignore {
    'config/config.lua'
}
