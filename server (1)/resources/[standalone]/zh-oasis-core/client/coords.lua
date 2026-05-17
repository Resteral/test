-- Numpad 4 Coordinate Grabber for Nexus

RegisterCommand('+getNexusCoords', function()
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    local heading = GetEntityHeading(ped)
    
    local x = math.floor(coords.x * 100) / 100
    local y = math.floor(coords.y * 100) / 100
    local z = math.floor(coords.z * 100) / 100
    local h = math.floor(heading * 100) / 100
    
    local str = string.format("vec4(%.2f, %.2f, %.2f, %.2f)", x, y, z, h)
    
    -- Send to clipboard using lib.setClipboard
    lib.setClipboard(str)
    
    lib.notify({
        title = 'NEXUS COORDS COPIED',
        description = str,
        type = 'success',
        icon = 'fas fa-map-marker-alt'
    })
    
    print("^2[NEXUS COORDS]^7 " .. str)
end, false)

RegisterKeyMapping('+getNexusCoords', 'Copy Coords to Clipboard (Nexus)', 'keyboard', 'NUMPAD4')
