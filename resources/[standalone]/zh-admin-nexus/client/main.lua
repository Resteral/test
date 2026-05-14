-- Nexus Admin: DEPRECATED (Functionality moved to zh-nexus-hub and zh-oasis-peds)

RegisterCommand('fixui', function()
    SetNuiFocus(false, false)
    SetNuiFocusKeepInput(false)
    TriggerEvent('qbx_core:client:Notify', "UI Recovery Initiated. Focus cleared.", "inform")
end)

RegisterKeyMapping('fixui', 'Emergency UI Reset', 'keyboard', 'F10')
