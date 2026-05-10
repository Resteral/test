fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'zh-vehicleactions'
description 'Slide over car & enter instantly with F, duck behind vehicle for cover shooting'
author 'ZH'
version '1.0.0'

shared_scripts {
    '@ox_lib/init.lua',
    '@qbx_core/modules/lib.lua',
}

client_scripts {
    '@qbx_core/modules/playerdata.lua',
    'client.lua',
}

dependencies {
    'ox_lib',
    'qbx_core',
}
