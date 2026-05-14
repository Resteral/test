fx_version 'cerulean'
game 'gta5'

shared_script '@ox_lib/init.lua'

description 'ZH Menus: Unified F1/F6 Experience'
author 'Antigravity'
version '1.0.0'

client_scripts {
    'client/main.lua',
    'client/radial.lua',
    'client/job_menus.lua'
}

dependencies {
    'ox_lib',
    'qbx_core'
}
