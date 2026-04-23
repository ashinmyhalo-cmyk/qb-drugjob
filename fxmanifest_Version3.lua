fx_version 'cerulean'
game 'gta5'

author 'Your Name'
description 'QBCore Drug Job - Sell Weed & Cocaine'
version '1.0.0'

shared_scripts {
    '@qb-core/shared/locale.lua',
    'config.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua'
}

client_scripts {
    'client/main.lua'
}

dependencies {
    'qb-core'
}