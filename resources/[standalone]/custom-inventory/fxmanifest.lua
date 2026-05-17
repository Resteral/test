fx_version 'cerulean'
game 'gta5'

description 'Custom Inventory System'
author '3D-Agent'
version '1.0.0'

shared_scripts {
    'shared/items.lua',
    'shared/config.lua',
}

client_scripts {
    'client/main.lua',
    'client/drops.lua',
    'client/hotbar.lua',
}

server_scripts {
    'server/main.lua',
    'server/commands.lua',
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/inventory.js',
}

exports {
    -- Client exports
    'OpenInventory',
    'CloseInventory',
    'GetPlayerItems',
    'HasItem',
}

server_exports {
    -- Server exports
    'GetInventory',
    'AddItem',
    'RemoveItem',
    'HasItem',
    'GetItemCount',
    'SetInventory',
    'ClearInventory',
}

lua54 'yes'
