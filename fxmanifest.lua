fx_version 'cerulean'
game 'gta5'
lua54 'yes'
author 'sanyo'
description 'Allows players to dive and search for materials underwater to sell'
version '1.0.0'

shared_script {
    '@ascend-base/shared/locale.lua',
    'locales/en.lua',
    'locales/*.lua',
    'config.lua'
}

server_script 'server.lua'

client_scripts {
    '@PolyZone/client.lua',
    '@PolyZone/BoxZone.lua',
    'client.lua'
}
