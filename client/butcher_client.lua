local config = require 'shared.config'
local callbackData = require 'shared.callback'
local onDuty, busy = true, false
PlayerJob = {}

local function triggerCallback(name, cb, ...)
    local args = {...}

    if name == 'lusty94_butcher:getPlayerItemAmount' then
        local amounts = lib.callback.await(name, false, args[1])
        cb(amounts)
        return
    end

    local requiredItems = callbackData.callbackRequirements[name]
    if not requiredItems then
        cb(false)
        return
    end

    local amount = tonumber(args[1])
    if not amount or amount ~= math.floor(amount) or amount < 1 or amount > 50 then
        cb(false)
        return
    end

    local amounts = lib.callback.await('lusty94_butcher:getPlayerItemAmount', false, requiredItems)
    if not amounts then
        cb(false)
        return
    end

    if name == 'lusty94_butcher:get:ProcessedChicken' then
        if amounts[1] < amount or amounts[2] < 1 then
            cb(false)
            return
        end
    elseif amounts[1] < amount then
        cb(false)
        return
    end

    if #amounts > 1 and name ~= 'lusty94_butcher:get:ProcessedChicken' and amounts[2] < amount then
        cb(false)
        return
    end

    cb(true)
end





--blips
local function createButcherBlip()
    if not config.blipEnable then return end
    local ButcherBlip = AddBlipForCoord(config.blipCoords.x, config.blipCoords.y, config.blipCoords.z)
    SetBlipSprite(ButcherBlip, 310)
    SetBlipColour(ButcherBlip, 5)
    SetBlipScale(ButcherBlip, 0.8)
    SetBlipAsShortRange(ButcherBlip, true)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentString('Cluckin Bell Butchers')
    EndTextCommandSetBlipName(ButcherBlip)
end

--selling ped
local function createButcherPed()
    local pedModel = config.sellingPedModel
    local pedCoords = config.sellingLocation
    lib.requestModel(pedModel, 10000)
    butcherPed = CreatePed(0, pedModel, pedCoords.x, pedCoords.y, pedCoords.z, true, false)
    SetEntityHeading(butcherPed, pedCoords.w)
    FreezeEntityPosition(butcherPed, true)
    SetEntityInvincible(butcherPed, true)
    SetBlockingOfNonTemporaryEvents(butcherPed, true)
    TaskStartScenarioInPlace(butcherPed, 'WORLD_HUMAN_CLIPBOARD', 0, true)
    exports.ox_target:addLocalEntity(butcherPed, {
        {
            name = 'butcherPed',
            icon = 'fa-solid fa-bars',
            label = locale('target_sell_products'),
            event = 'lusty94_butcher:client:SellItems',
            groups = config.jobName,
            distance = 2.0,
        }
    })
end



-- function to lock inventory to prevent exploits
local function lockInventory(toggle)
    if toggle then
        LocalPlayer.state.invBusy = true
    else
        LocalPlayer.state.invBusy = false
    end
end

-------------------------------------< PICK CHICKEN >----------------------------------

RegisterNetEvent('lusty94_butcher:client:PickChicken', function()
    if onDuty then
        if busy then
            exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('busy'))
        else
            if IsEntityAttached(chickenPed) then
                exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('chicken_already'))
            else
                busy = true
                lockInventory(true)
                if lib.progressCircle({ 
                    duration = config.pickTime, 
                    label = locale('progress_pick'), 
                    position = 'bottom', 
                    useWhileDead = false, 
                    canCancel = true, 
                    disable = { car = true, move = true }, 
                    anim = { dict = config.pickChicken.dict, clip = config.pickChicken.anim },
                }) then
                    local playerPed = PlayerPedId()
                    local playerCoords = GetEntityCoords(playerPed)
                    local chickenModel = 'a_c_hen'
                    lib.requestModel(chickenModel, 5000)         
                    chickenPed = CreatePed(0, chickenModel, playerCoords.x, playerCoords.y, playerCoords.z, 0, true, true)
                    AttachEntityToEntity(chickenPed, playerPed, GetPedBoneIndex(playerPed, 57005), 0.12, 0.0, 0.0, 0.0, 255.0, 30.0, true, true, false, true, 1, true)
                    local dict = 'move_weapon@jerrycan@generic'
                    local anim = 'idle'
                    lib.requestAnimDict(dict, 10000)
                    TaskPlayAnim(playerPed, dict, anim, 1.0, -1.0, 1.0, 51, 11, 0, 0, 0)
                    busy = false
                    lockInventory(false)
                    exports.qbx_core:Notify(locale('butcher'), 'success', 5000, locale('picked_chicken'))
                else 
                    busy = false
                    lockInventory(false)
                    ClearPedTasks(playerPed)
                    exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('cancelled'))
                end
                
            end
        end
    else
        exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('duty'))
    end
end)

-----------------------------------------< PLUCK CHICKEN >-----------------------------------
RegisterNetEvent('lusty94_butcher:client:PluckChicken', function()
    if onDuty then
        if busy then
            exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('busy'))
        else
            if IsEntityAttached(chickenPed) then
                RemoveAnimDict('move_weapon@jerrycan@generic')
                busy = true
                lockInventory(true)
                if lib.progressCircle({ 
                    duration = config.pluckTime, 
                    label = locale('progress_pluck'), 
                    position = 'bottom', 
                    useWhileDead = false, 
                    canCancel = true, 
                    disable = { car = true, move = true },
                    anim = { dict = config.pluckChicken.dict, clip = config.pluckChicken.anim },
                }) then
                    TriggerServerEvent('lusty94_butcher:server:PluckChicken')
                    exports.qbx_core:Notify(locale('butcher'), 'success', 5000, locale('plucked_chicken'))
                    DeleteEntity(chickenPed)
                    busy = false
                    lockInventory(false)
                else 
                    busy = false
                    lockInventory(false)
                    exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('cancelled'))
                end
            else
                exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('no_chicken'))
            end
        end
    else
        exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('duty'))
    end
end)



----------------------------------------< PROCESS CHICKEN >-----------------------------------
RegisterNetEvent('lusty94_butcher:client:ProcessChicken', function()
    if onDuty then
        local playerPed = PlayerPedId()
        local requiredItems = {"pluckedchicken"}
        local requiredAmount = 1 -- dont touch
        if busy then
            exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('busy'))
        else
            triggerCallback('lusty94_butcher:getPlayerItemAmount', function(amounts)
                if amounts then
                    local minAmount = math.min(math.floor(amounts[1] / requiredAmount))
                    local input = lib.inputDialog(locale('dialog_process_title'), {
                        { type = 'input', placeholder = locale('dialog_process_question'), icon = 'question', disabled = true },
                        { type = 'slider', required = true, default = 1, min = 1, max = minAmount },
                        { type = 'input', placeholder = locale('dialog_process_available', amounts[1]), icon = 'bars', disabled = true },
                    })
                    if input then
                        local amount = tonumber(input[2])
                        if amount and amount > 0 then
                            triggerCallback('lusty94_butcher:get:PluckedChicken', function(HasItems)
                                if HasItems then
                                    busy = true
                                    lockInventory(true)
                                    if lib.progressCircle({
                                        duration = 3000 * amount, -- edit processing timer here
                                        label = locale('progress_process'),
                                        position = 'bottom',
                                        useWhileDead = false,
                                        canCancel = true,
                                        disable = { car = true, move = true },
                                        anim = { dict = config.processChicken.dict, clip = config.processChicken.anim },
                                    }) then
                                        TriggerServerEvent('lusty94_butcher:server:ProcessChicken', amount)
                                        busy = false
                                        lockInventory(false)
                                    else
                                        busy = false
                                        lockInventory(false)
                                        exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('cancelled'))
                                    end
                                else
                                    exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('not_enough'))
                                end
                            end, amount)
                        else
                            exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('invalid_amount'))
                        end
                    else
                        exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('cancelled'))
                    end
                else
                    exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('need_items', requiredAmount, locale('item_plucked')))
                end
            end, requiredItems)
        end
    else
        exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('duty'))
    end 
end)


RegisterNetEvent('lusty94_butcher:client:ProcessChickenBreast', function()
    if onDuty then
        local playerPed = PlayerPedId()
        local requiredItems = {"processedchicken"}
        local requiredAmount = 1 -- dont touch
        if busy then
            exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('busy'))
        else
            triggerCallback('lusty94_butcher:getPlayerItemAmount', function(amounts)
                if amounts then
                    local minAmount = math.min(math.floor(amounts[1] / requiredAmount))
                    local input = lib.inputDialog(locale('dialog_process_title'), {
                        { type = 'input', placeholder = locale('dialog_process_question'), icon = 'question', disabled = true },
                        { type = 'slider', required = true, default = 1, min = 1, max = minAmount },
                        { type = 'input', placeholder = locale('dialog_process_available', amounts[1]), icon = 'bars', disabled = true },
                    })
                    if input then
                        local amount = tonumber(input[2])
                        if amount and amount > 0 then
                            triggerCallback('lusty94_butcher:get:ProcessedChicken', function(HasItems)
                                if HasItems then
                                    busy = true
                                    lockInventory(true)
                                    if lib.progressCircle({
                                        duration = 3000 * amount, -- edit processing timer here
                                        label = locale('progress_process'),
                                        position = 'bottom',
                                        useWhileDead = false,
                                        canCancel = true,
                                        disable = { car = true, move = true },
                                        anim = { dict = config.processChicken.dict, clip = config.processChicken.anim },
                                    }) then
                                        TriggerServerEvent('lusty94_butcher:server:ProcessChickenBreast', amount)
                                        busy = false
                                        lockInventory(false)
                                    else
                                        busy = false
                                        lockInventory(false)
                                        exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('cancelled'))
                                    end
                                else
                                    exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('not_enough'))
                                end
                            end, amount)
                        else
                            exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('invalid_amount'))
                        end
                    else
                        exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('cancelled'))
                    end
                else
                    exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('need_items', requiredAmount, locale('item_processed')))
                end
            end, requiredItems)
        end
    else
        exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('duty'))
    end
end)


RegisterNetEvent('lusty94_butcher:client:ProcessChickenThighs', function()
    if onDuty then
        local playerPed = PlayerPedId()
        local requiredItems = {"processedchicken"}
        local requiredAmount = 1 -- dont touch
        if busy then
            exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('busy'))
        else
            triggerCallback('lusty94_butcher:getPlayerItemAmount', function(amounts)
                if amounts then
                    local minAmount = math.min(math.floor(amounts[1] / requiredAmount))
                    local input = lib.inputDialog(locale('dialog_process_title'), {
                        { type = 'input', placeholder = locale('dialog_process_question'), icon = 'question', disabled = true },
                        { type = 'slider', required = true, default = 1, min = 1, max = minAmount },
                        { type = 'input', placeholder = locale('dialog_process_available', amounts[1]), icon = 'bars', disabled = true },
                    })
                    if input then
                        local amount = tonumber(input[2])
                        if amount and amount > 0 then
                            triggerCallback('lusty94_butcher:get:ProcessedChicken', function(HasItems)
                                if HasItems then
                                    busy = true
                                    lockInventory(true)
                                    if lib.progressCircle({
                                        duration = 3000 * amount, -- edit processing timer here
                                        label = locale('progress_process'),
                                        position = 'bottom',
                                        useWhileDead = false,
                                        canCancel = true,
                                        disable = { car = true, move = true },
                                        anim = { dict = config.processChicken.dict, clip = config.processChicken.anim },
                                    }) then
                                        TriggerServerEvent('lusty94_butcher:server:ProcessChickenThighs', amount)
                                        busy = false
                                        lockInventory(false)
                                    else
                                        busy = false
                                        lockInventory(false)
                                        exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('cancelled'))
                                    end
                                else
                                    exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('not_enough'))
                                end
                            end, amount)
                        else
                            exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('invalid_amount'))
                        end
                    else
                        exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('cancelled'))
                    end
                else
                    exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('need_items', requiredAmount, locale('item_processed')))
                end
            end, requiredItems)
        end
    else
        exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('duty'))
    end 
end)


RegisterNetEvent('lusty94_butcher:client:ProcessChickenWings', function()
    if onDuty then
        local playerPed = PlayerPedId()
        local requiredItems = {"processedchicken"}
        local requiredAmount = 1 -- dont touch
        if busy then
            exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('busy'))
        else
            triggerCallback('lusty94_butcher:getPlayerItemAmount', function(amounts)
                if amounts then
                    local minAmount = math.min(math.floor(amounts[1] / requiredAmount))
                    local input = lib.inputDialog(locale('dialog_process_title'), {
                        { type = 'input', placeholder = locale('dialog_process_question'), icon = 'question', disabled = true },
                        { type = 'slider', required = true, default = 1, min = 1, max = minAmount },
                        { type = 'input', placeholder = locale('dialog_process_available', amounts[1]), icon = 'bars', disabled = true },
                    })
                    if input then
                        local amount = tonumber(input[2])
                        if amount and amount > 0 then
                            triggerCallback('lusty94_butcher:get:ProcessedChicken', function(HasItems)
                                if HasItems then
                                    busy = true
                                    lockInventory(true)
                                    if lib.progressCircle({
                                        duration = 3000 * amount, -- edit processing timer here
                                        label = locale('progress_process'),
                                        position = 'bottom',
                                        useWhileDead = false,
                                        canCancel = true,
                                        disable = { car = true, move = true },
                                        anim = { dict = config.processChicken.dict, clip = config.processChicken.anim },
                                    }) then
                                        TriggerServerEvent('lusty94_butcher:server:ProcessChickenWings', amount)
                                        busy = false
                                        lockInventory(false)
                                    else
                                        busy = false
                                        lockInventory(false)
                                        exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('cancelled'))
                                    end
                                else
                                    exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('not_enough'))
                                end
                            end, amount)
                        else
                            exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('invalid_amount'))
                        end
                    else
                        exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('cancelled'))
                    end
                else
                    exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('need_items', requiredAmount, locale('item_processed')))
                end
            end, requiredItems)
        end
    else
        exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('duty'))
    end  
end)


RegisterNetEvent('lusty94_butcher:client:ProcessChickenDrumSticks', function()
    if onDuty then
        local playerPed = PlayerPedId()
        local requiredItems = {"processedchicken"}
        local requiredAmount = 1 -- dont touch
        if busy then
            exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('busy'))
        else
            triggerCallback('lusty94_butcher:getPlayerItemAmount', function(amounts)
                if amounts then
                    local minAmount = math.min(math.floor(amounts[1] / requiredAmount))
                    local input = lib.inputDialog(locale('dialog_process_title'), {
                        { type = 'input', placeholder = locale('dialog_process_question'), icon = 'question', disabled = true },
                        { type = 'slider', required = true, default = 1, min = 1, max = minAmount },
                        { type = 'input', placeholder = locale('dialog_process_available', amounts[1]), icon = 'bars', disabled = true },
                    })
                    if input then
                        local amount = tonumber(input[2])
                        if amount and amount > 0 then
                            triggerCallback('lusty94_butcher:get:ProcessedChicken', function(HasItems)
                                if HasItems then
                                    busy = true
                                    lockInventory(true)
                                    if lib.progressCircle({
                                        duration = 3000 * amount, -- edit processing timer here
                                        label = locale('progress_process'),
                                        position = 'bottom',
                                        useWhileDead = false,
                                        canCancel = true,
                                        disable = { car = true, move = true },
                                        anim = { dict = config.processChicken.dict, clip = config.processChicken.anim },
                                    }) then
                                        TriggerServerEvent('lusty94_butcher:server:ProcessChickenDrumSticks', amount)
                                        busy = false
                                        lockInventory(false)
                                    else
                                        busy = false
                                        lockInventory(false)
                                        exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('cancelled'))
                                    end
                                else
                                    exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('not_enough'))
                                end
                            end, amount)
                        else
                            exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('invalid_amount'))
                        end
                    else
                        exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('cancelled'))
                    end
                else
                    exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('need_items', requiredAmount, locale('item_processed')))
                end
            end, requiredItems)
        end
    else
        exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('duty'))
    end
end)


RegisterNetEvent('lusty94_butcher:client:ProcessChickenLegs', function()
    if onDuty then
        local playerPed = PlayerPedId()
        local requiredItems = {"processedchicken"}
        local requiredAmount = 1 -- dont touch
        if busy then
            exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('busy'))
        else
            triggerCallback('lusty94_butcher:getPlayerItemAmount', function(amounts)
                if amounts then
                    local minAmount = math.min(math.floor(amounts[1] / requiredAmount))
                    local input = lib.inputDialog(locale('dialog_process_title'), {
                        { type = 'input', placeholder = locale('dialog_process_question'), icon = 'question', disabled = true },
                        { type = 'slider', required = true, default = 1, min = 1, max = minAmount },
                        { type = 'input', placeholder = locale('dialog_process_available', amounts[1]), icon = 'bars', disabled = true },
                    })
                    if input then
                        local amount = tonumber(input[2])
                        if amount and amount > 0 then
                            triggerCallback('lusty94_butcher:get:ProcessedChicken', function(HasItems)
                                if HasItems then
                                    busy = true
                                    lockInventory(true)
                                    if lib.progressCircle({
                                        duration = 3000 * amount, -- edit processing timer here
                                        label = locale('progress_process'),
                                        position = 'bottom',
                                        useWhileDead = false,
                                        canCancel = true,
                                        disable = { car = true, move = true },
                                        anim = { dict = config.processChicken.dict, clip = config.processChicken.anim },
                                    }) then
                                        TriggerServerEvent('lusty94_butcher:server:ProcessChickenLegs', amount)
                                        busy = false
                                        lockInventory(false)
                                    else
                                        busy = false
                                        lockInventory(false)
                                        exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('cancelled'))
                                    end
                                else
                                    exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('not_enough'))
                                end
                            end, amount)
                        else
                            exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('invalid_amount'))
                        end
                    else
                        exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('cancelled'))
                    end
                else
                    exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('need_items', requiredAmount, locale('item_processed')))
                end
            end, requiredItems)
        end
    else
        exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('duty'))
    end 
end)


-------------------------------------< PACK CHICKEN >-----------------------------------

RegisterNetEvent('lusty94_butcher:client:PackChickenBreast', function()
    if onDuty then
        local playerPed = PlayerPedId()
        local requiredItems = {"chickenbreast", "foodpackaging"}
        local requiredAmount = 1 -- dont touch
        if busy then
            exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('busy'))
        else
            triggerCallback('lusty94_butcher:getPlayerItemAmount', function(amounts)
                if amounts then
                    local minAmount = math.min(math.floor(amounts[1] / requiredAmount))
                    local input = lib.inputDialog(locale('dialog_pack_title'), {
                        { type = 'input', placeholder = locale('dialog_pack_question'), icon = 'question', disabled = true },
                        { type = 'slider', required = true, default = 1, min = 1, max = minAmount },
                        { type = 'input', placeholder = locale('dialog_pack_available', amounts[1]), icon = 'bars', disabled = true },
                    })
                    if input then
                        local amount = tonumber(input[2])
                        if amount and amount > 0 then
                            triggerCallback('lusty94_butcher:get:ChickenBreast', function(HasItems)
                                if HasItems then
                                    busy = true
                                    lockInventory(true)
                                    if lib.progressCircle({
                                        duration = 3000 * amount, -- edit processing timer here
                                        label = locale('progress_pack'),
                                        position = 'bottom',
                                        useWhileDead = false,
                                        canCancel = true,
                                        disable = { car = true, move = true },
                                        anim = { dict = config.packChicken.dict, clip = config.packChicken.anim },
                                    }) then
                                        TriggerServerEvent('lusty94_butcher:server:PackChickenBreast', amount)
                                        busy = false
                                        lockInventory(false)
                                    else
                                        busy = false
                                        lockInventory(false)
                                        exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('cancelled'))
                                    end
                                else
                                    exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('not_enough'))
                                end
                            end, amount)
                        else
                            exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('invalid_amount'))
                        end
                    else
                        exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('cancelled'))
                    end
                else
                    exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('need_items', requiredAmount, locale('item_breast')))
                end
            end, requiredItems)
        end
    else
        exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('duty'))
    end
end)


RegisterNetEvent('lusty94_butcher:client:PackChickenThighs', function()
    if onDuty then
        local playerPed = PlayerPedId()
        local requiredItems = {"chickenthighs", "foodpackaging"}
        local requiredAmount = 1 -- dont touch
        if busy then
            exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('busy'))
        else
            triggerCallback('lusty94_butcher:getPlayerItemAmount', function(amounts)
                if amounts then
                    local minAmount = math.min(math.floor(amounts[1] / requiredAmount))
                    local input = lib.inputDialog(locale('dialog_pack_title'), {
                        { type = 'input', placeholder = locale('dialog_pack_question'), icon = 'question', disabled = true },
                        { type = 'slider', required = true, default = 1, min = 1, max = minAmount },
                        { type = 'input', placeholder = locale('dialog_pack_available', amounts[1]), icon = 'bars', disabled = true },
                    })
                    if input then
                        local amount = tonumber(input[2])
                        if amount and amount > 0 then
                            triggerCallback('lusty94_butcher:get:ChickenThighs', function(HasItems)
                                if HasItems then
                                    busy = true
                                    lockInventory(true)
                                    if lib.progressCircle({
                                        duration = 3000 * amount, -- edit processing timer here
                                        label = locale('progress_pack'),
                                        position = 'bottom',
                                        useWhileDead = false,
                                        canCancel = true,
                                        disable = { car = true, move = true },
                                        anim = { dict = config.packChicken.dict, clip = config.packChicken.anim },
                                    }) then
                                        TriggerServerEvent('lusty94_butcher:server:PackChickenThighs', amount)
                                        busy = false
                                        lockInventory(false)
                                    else
                                        busy = false
                                        lockInventory(false)
                                        exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('cancelled'))
                                    end
                                else
                                    exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('not_enough'))
                                end
                            end, amount)
                        else
                            exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('invalid_amount'))
                        end
                    else
                        exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('cancelled'))
                    end
                else
                    exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('need_items', requiredAmount, locale('item_thighs')))
                end
            end, requiredItems)
        end
    else
        exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('duty'))
    end
end)


RegisterNetEvent('lusty94_butcher:client:PackChickenWings', function()
    if onDuty then
        local playerPed = PlayerPedId()
        local requiredItems = {"chickenwings", "foodpackaging"}
        local requiredAmount = 1 -- dont touch
        if busy then
            exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('busy'))
        else
            triggerCallback('lusty94_butcher:getPlayerItemAmount', function(amounts)
                if amounts then
                    local minAmount = math.min(math.floor(amounts[1] / requiredAmount))
                    local input = lib.inputDialog(locale('dialog_pack_title'), {
                        { type = 'input', placeholder = locale('dialog_pack_question'), icon = 'question', disabled = true },
                        { type = 'slider', required = true, default = 1, min = 1, max = minAmount },
                        { type = 'input', placeholder = locale('dialog_pack_available', amounts[1]), icon = 'bars', disabled = true },
                    })
                    if input then
                        local amount = tonumber(input[2])
                        if amount and amount > 0 then
                            triggerCallback('lusty94_butcher:get:ChickenWings', function(HasItems)
                                if HasItems then
                                    busy = true
                                    lockInventory(true)
                                    if lib.progressCircle({
                                        duration = 3000 * amount, -- edit processing timer here
                                        label = locale('progress_pack'),
                                        position = 'bottom',
                                        useWhileDead = false,
                                        canCancel = true,
                                        disable = { car = true, move = true },
                                        anim = { dict = config.packChicken.dict, clip = config.packChicken.anim },
                                    }) then
                                        TriggerServerEvent('lusty94_butcher:server:PackChickenWings', amount)
                                        busy = false
                                        lockInventory(false)
                                    else
                                        busy = false
                                        lockInventory(false)
                                        exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('cancelled'))
                                    end
                                else
                                    exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('not_enough'))
                                end
                            end, amount)
                        else
                            exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('invalid_amount'))
                        end
                    else
                        exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('cancelled'))
                    end
                else
                    exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('need_items', requiredAmount, locale('item_wings')))
                end
            end, requiredItems)
        end
    else
        exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('duty'))
    end  
end)


RegisterNetEvent('lusty94_butcher:client:PackChickenDrumSticks', function()
    if onDuty then
        local playerPed = PlayerPedId()
        local requiredItems = {"chickendrumsticks", "foodpackaging"}
        local requiredAmount = 1 -- dont touch
        if busy then
            exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('busy'))
        else
            triggerCallback('lusty94_butcher:getPlayerItemAmount', function(amounts)
                if amounts then
                    local minAmount = math.min(math.floor(amounts[1] / requiredAmount))
                    local input = lib.inputDialog(locale('dialog_pack_title'), {
                        { type = 'input', placeholder = locale('dialog_pack_question'), icon = 'question', disabled = true },
                        { type = 'slider', required = true, default = 1, min = 1, max = minAmount },
                        { type = 'input', placeholder = locale('dialog_pack_available', amounts[1]), icon = 'bars', disabled = true },
                    })
                    if input then
                        local amount = tonumber(input[2])
                        if amount and amount > 0 then
                            triggerCallback('lusty94_butcher:get:ChickenDrumSticks', function(HasItems)
                                if HasItems then
                                    busy = true
                                    lockInventory(true)
                                    if lib.progressCircle({
                                        duration = 3000 * amount, -- edit processing timer here
                                        label = locale('progress_pack'),
                                        position = 'bottom',
                                        useWhileDead = false,
                                        canCancel = true,
                                        disable = { car = true, move = true },
                                        anim = { dict = config.packChicken.dict, clip = config.packChicken.anim },
                                    }) then
                                        TriggerServerEvent('lusty94_butcher:server:PackChickenDrumSticks', amount)
                                        busy = false
                                        lockInventory(false)
                                    else
                                        busy = false
                                        lockInventory(false)
                                        exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('cancelled'))
                                    end
                                else
                                    exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('not_enough'))
                                end
                            end, amount)
                        else
                            exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('invalid_amount'))
                        end
                    else
                        exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('cancelled'))
                    end
                else
                    exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('need_items', requiredAmount, locale('item_drumsticks')))
                end
            end, requiredItems)
        end
    else
        exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('duty'))
    end  
end)


RegisterNetEvent('lusty94_butcher:client:PackChickenLegs', function()
    if onDuty then
        local playerPed = PlayerPedId()
        local requiredItems = {"chickenlegs", "foodpackaging"}
        local requiredAmount = 1 -- dont touch
        if busy then
            exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('busy'))
        else
            triggerCallback('lusty94_butcher:getPlayerItemAmount', function(amounts)
                if amounts then
                    local minAmount = math.min(math.floor(amounts[1] / requiredAmount))
                    local input = lib.inputDialog(locale('dialog_pack_title'), {
                        { type = 'input', placeholder = locale('dialog_pack_question'), icon = 'question', disabled = true },
                        { type = 'slider', required = true, default = 1, min = 1, max = minAmount },
                        { type = 'input', placeholder = locale('dialog_pack_available', amounts[1]), icon = 'bars', disabled = true },
                    })
                    if input then
                        local amount = tonumber(input[2])
                        if amount and amount > 0 then
                            triggerCallback('lusty94_butcher:get:ChickenLegs', function(HasItems)
                                if HasItems then
                                    busy = true
                                    lockInventory(true)
                                    if lib.progressCircle({
                                        duration = 3000 * amount, -- edit processing timer here
                                        label = locale('progress_pack'),
                                        position = 'bottom',
                                        useWhileDead = false,
                                        canCancel = true,
                                        disable = { car = true, move = true },
                                        anim = { dict = config.packChicken.dict, clip = config.packChicken.anim },
                                    }) then
                                        TriggerServerEvent('lusty94_butcher:server:PackChickenLegs', amount)
                                        busy = false
                                        lockInventory(false)
                                    else
                                        busy = false
                                        lockInventory(false)
                                        exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('cancelled'))
                                    end
                                else
                                    exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('not_enough'))
                                end
                            end, amount)
                        else
                            exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('invalid_amount'))
                        end
                    else
                        exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('cancelled'))
                    end
                else
                    exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('need_items', requiredAmount, locale('item_legs')))
                end
            end, requiredItems)
        end
    else
        exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('duty'))
    end  
end)




--give items
RegisterNetEvent('lusty94_butcher:client:GiveItems', function()
    if onDuty then
        local input = lib.inputDialog(locale('dialog_packaging_title'), {
            {
                type = 'slider', 
                label = locale('dialog_packaging_amount'),
                icon = 'arrow-right',
                min = 1,
                max = 50,
                default = 1,
                },
            })
        if input then
            local amount = input[1]
            TriggerServerEvent('lusty94_butcher:server:GiveItems', 2, amount)
        end
    else
        exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('duty'))
    end
end)








--sell items
RegisterNetEvent('lusty94_butcher:client:SellItems', function()
    if onDuty then
        local input = lib.inputDialog(locale('dialog_seller_title'), {
            {
                type = 'select',
                label = locale('dialog_seller_label'),
                description = locale('dialog_seller_description'),
                icon = 'arrow-right', 
                options = { 
                    { value = 'chickenbreastpack',       label = locale('sell_option_breast') },
                    { value = 'chickenthighspack',       label = locale('sell_option_thighs') },
                    { value = 'chickenwingspack',        label = locale('sell_option_wings') },
                    { value = 'chickendrumstickspack',   label = locale('sell_option_drumsticks') },
                    { value = 'chickenlegspack',         label = locale('sell_option_legs') },
                }, 
            },
        })
        if input then
            local item = tostring(input[1])
            local price
            if item == 'chickenbreastpack' then 
                price = config.sellingItems.chickenBreast.price 
            elseif item == 'chickenthighspack' then 
                price = config.sellingItems.chickenThighs.price 
            elseif item == 'chickenwingspack' then 
                price = config.sellingItems.chickenWings.price 
            elseif item == 'chickendrumstickspack' then 
                price = config.sellingItems.chickenDrumsticks.price 
            elseif item == 'chickenlegspack' then 
                price = config.sellingItems.chickenLegs.price
            end
            local alert = lib.alertDialog({
                header = locale('sell_info_title'),
                content = locale('sell_info_content', config.cashSymbol, price),
                centered = true,
                cancel = false,
            })
            if alert then
                TriggerServerEvent('lusty94_butcher:server:SellItems', item)
            end
        end
    else
        exports.qbx_core:Notify(locale('butcher'), 'error', 5000, locale('duty'))
    end
end)



-----------------------------------------< JOB & MANAGEMENT >-----------------------------------------
RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    PlayerData = QBX.PlayerData
    PlayerJob = PlayerData.job
    if PlayerJob.onduty then
        if PlayerJob.type == config.jobName then
            TriggerServerEvent('QBCore:ToggleDuty')
        end
    end
end)

RegisterNetEvent('QBCore:Client:OnJobUpdate', function(JobInfo)
    PlayerJob = JobInfo
    onDuty = PlayerJob.onduty
end)

RegisterNetEvent('QBCore:Client:SetDuty', function(duty)
    onDuty = duty
end)



--dont touch
CreateThread(function()
    createButcherBlip()
    createButcherPed()
end)

AddEventHandler('onResourceStop', function(resource)
	if resource == GetCurrentResourceName() then
        busy = false
        exports.ox_target:removeLocalEntity(butcherPed, 'butcherPed')
        DeletePed(butcherPed)
        for _, v in pairs(config.jobAreas) do exports.ox_target:removeZone(v.name) end
        if IsEntityAttached(chickenPed) then
            DeletePed(chickenPed)
            ClearPedTasks(PlayerPedId())
        end
        print(string.format('^5--<^3!^5>-- ^7| Lusty94 |^5 ^5--<^3!^5>--^7 %s ^5--<^3!^5>--^7', locale('console_stopped', GetResourceMetadata(GetCurrentResourceName(), 'version', 0))))
    end
end)