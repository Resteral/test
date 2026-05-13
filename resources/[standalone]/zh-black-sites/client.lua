local blackSiteEntrance = vec3(1200.0, -3100.0, 5.0) -- Example secret hatch

exports.ox_target:addBoxZone({
    coords = blackSiteEntrance,
    size = vec3(2.0, 2.0, 2.0),
    rotation = 0.0,
    options = {
        {
            label = "Swipe Black-Site Keycard",
            icon = "fas fa-id-card-clip",
            item = "black_site_keycard",
            onSelect = function()
                EnterBlackSite()
            end
        }
    }
})

function EnterBlackSite()
    if lib.progressBar({
        duration = 3000,
        label = "Authenticating bio-metrics...",
        useWhileDead = false,
        canCancel = true,
        anim = { dict = 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@', clip = 'machinery_loop_worker' }
    }) then
        DoScreenFadeOut(500)
        Wait(500)
        SetEntityCoords(cache.ped, 1000.0, 1000.0, -100.0) -- Deep underground
        DoScreenFadeIn(500)
        lib.notify({title = 'Black-Site Access', description = 'Welcome to Sector-X. Maximum purity enabled.', type = 'success'})
    end
end

-- Elite Lab Bench at Black Site
exports.ox_target:addModel(`prop_v_ret_fh_bench_01`, {
    {
        label = "Ransom Grade Synthesis",
        icon = "fas fa-atom",
        onSelect = function()
            OpenEliteSynthesis()
        end
    }
})

function OpenEliteSynthesis()
    lib.registerContext({
        id = 'elite_synthesis',
        title = 'BLACK_SITE_PHARMACEUTICALS',
        options = {
            {
                title = 'Ransom Pure Gold (Meth)',
                description = '100% Purity | 50% Higher Value',
                icon = 'fas fa-pills',
                onSelect = function()
                    -- Synthesis Logic
                end
            }
        }
    })
    lib.showContext('elite_synthesis')
end
