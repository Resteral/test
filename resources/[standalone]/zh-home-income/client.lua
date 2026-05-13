local activeNodes = {}

exports.ox_target:addModel({`prop_printer_01`, `prop_computer_01`}, {
    {
        label = "Initialize Operation",
        icon = "fas fa-plug-circle-bolt",
        onSelect = function(data)
            InitializeNode(data.entity)
        end,
        canInteract = function()
            return GetInteriorFromEntity(cache.ped) ~= 0
        end
    }
})

function InitializeNode(entity)
    local model = GetEntityModel(entity)
    local type = (model == `prop_printer_01`) and 'Counterfeit' or 'Data Skim'
    
    if lib.progressBar({
        duration = 5000,
        label = "Configuring " .. type .. " node...",
        useWhileDead = false,
        canCancel = true,
        anim = { dict = 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@', clip = 'machinery_loop_worker' }
    }) then
        TriggerServerEvent('zh-home:server:startPassive', type)
    end
end
