fx_version 'cerulean'
game 'gta5'

description 'Custom Inventory System'
author '3D-Agent'
version '2.42.1'

shared_scripts {
    'shared/items.lua',
    'shared/config.lua',
}

client_scripts {
    'client/main.lua',
    'client/drops.lua',
    'client/hotbar.lua',
    'client/backpack.lua',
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
    'html/backpack.js',
    'html/images/*.png',
}

exports {
    -- Client exports
    'OpenInventory',
    'CloseInventory',
    'GetPlayerItems',
    'HasItem',
    'GetEquippedBackpack',
    'IsBackpackOpen',
    'GetItemDef',
    -- Ox compatibility client exports
    'GetPlayerWeight',
    'GetPlayerMaxWeight',
    'Search',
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
    'GetBackpackInventory',
    -- Ox compatibility server exports
    'Search',
    'GetPlayerItems',
    'GetItem',
    'RegisterStash',
    'forceOpenInventory',
    'SetMaxWeight',
    'registerHook',
    'RegisterShop',
}

lua54 'yes'
