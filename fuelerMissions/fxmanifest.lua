fx_version "cerulean"
game "gta5"

title "Fueler Job"
description "Fueler Job"
author "Vector"

client_scripts {
    "client/cl.lua",
    "client/clEvents.lua"
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    "server/sv.lua"
}

shared_scripts {
    "config.lua"
}