fx_version 'cerulean'

game 'gta5'

author 'Lusty94'

name "lusty94_butcher"

description 'Butcher job script for qbx_core, ox_lib and ox_inventory'

version '2.2.0'

lua54 'yes'

ox_lib 'locale'

dependencies {
    'qbx_core',
    'ox_lib',
    'ox_inventory',
    'ox_target',
}

shared_scripts {
    '@ox_lib/init.lua',
    '@qbx_core/modules/lib.lua', -- the qbx table: plates, vehicles, drawText and more
    'shared/types.lua',
}

client_script {
    '@qbx_core/modules/playerdata.lua', -- keeps QBX.PlayerData up to date
    'client/butcher_client.lua',
    'shared/targets.lua',
    'shared/menus.lua',
}


server_scripts { 
    'server/butcher_server.lua',
}


files {
    'shared/config.lua',
    'shared/callback.lua',
    'locales/*.json',
}

escrow_ignore {
    'client/**.lua',
    'server/**.lua',
    'shared/**.lua',
}