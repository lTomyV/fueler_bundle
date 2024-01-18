fx_version "cerulean"
game "gta5"

title "Buyable Gas Stations"
description "Manageable Gas Stations"
author "Vector"

client_scripts {
    "client/cl.lua",
    "client/clEvents.lua"
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    "server/sv.lua",
    "server/callbacks.lua"
}

shared_scripts {
    "config.lua"
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/index.js',
    'html/reset.css',
    'html/img/*',
  }