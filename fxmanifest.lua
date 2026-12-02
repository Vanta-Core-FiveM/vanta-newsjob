fx_version 'cerulean'
game 'gta5'
lua54 'yes'
name 'vanta-newsjob'
author 'Vanta Core (based on qb-newsjob by Kakarot)'
description 'The Weazel News job for Vanta Core: news van and helicopter, camera with news and film overlays, microphones'
version '2.0.0'
repository 'https://github.com/Vanta-Core-FiveM/vanta-newsjob'

-- Resources that depend on qb-newsjob run with this one instead.
provide 'qb-newsjob'

shared_scripts {
    '@vanta-core/shared/locale.lua',
    'locales/en.lua',
    'locales/*.lua',
    'config.lua',
}

-- No PolyZone or qb-menu needed: lib/zones.lua does the box checks and the menus are in the page.
client_scripts {
    'lib/client.lua',
    'lib/zones.lua',
    'client/main.lua',
    'client/equipment.lua',
}

server_script 'server/main.lua'

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/vanta.css',
    'html/news.css',
    'html/icons.js',
    'html/app.js',
}

dependency 'vanta-core'
