lib.versionCheck('katanadesk/lusty94_butcher')
local config = require 'shared.config'
local callbackData = require 'shared.callback'
local QBCore = exports['qb-core']:GetCoreObject()
local allowedItems = callbackData.allowedItems

local function getItemCount(src, item)
    return exports.ox_inventory:GetItemCount(src, item) or 0
end

local function validAmount(amount)
    if type(amount) ~= 'number' or amount ~= math.floor(amount) then
        return nil
    end
    if amount < 1 or amount > 50 then
        return nil
    end
    return amount
end

local actionCooldown = {}

local function cooldownActive(src)
    local now = GetGameTimer()
    if actionCooldown[src] and now - actionCooldown[src] < 500 then
        return true
    end
    actionCooldown[src] = now
    return false
end

local function consumeItems(src, requirements)
    for _, requirement in ipairs(requirements) do
        if getItemCount(src, requirement.item) < requirement.amount then
            return false
        end
    end

    for _, requirement in ipairs(requirements) do
        if requirement.remove ~= false then
            if not exports.ox_inventory:RemoveItem(src, requirement.item, requirement.amount) then
                return false
            end
        end
    end

    return true
end

--add items
local function addItem(src, item, amount)
    local player = exports.qbx_core:GetPlayer(src)
    local canCarryItem = exports.ox_inventory:CanCarryItem(src, item, amount)

    if not player then
        return
    end

    if not canCarryItem then
        exports.qbx_core:Notify(src, locale('butcher'), 'error', 5000, locale('cant_carry'))
    end

    if player and canCarryItem then
        exports.ox_inventory:AddItem(src, item, amount)
    end
end

-- Read-only inventory callback. The client cannot choose arbitrary items or mutate state.
lib.callback.register('lusty94_butcher:getPlayerItemAmount', function(source, requiredItems)
    if type(requiredItems) ~= 'table' or #requiredItems < 1 or #requiredItems > 10 then
        return false
    end

    local amounts = {}
    for _, item in ipairs(requiredItems) do
        if type(item) ~= 'string' or not allowedItems[item] then
            return false
        end

        local count = getItemCount(source, item)
        if count < 1 then
            return false
        end
        amounts[#amounts + 1] = count
    end

    return amounts
end)



--------------------------------< EVENTS >-------------------------


--give items
RegisterNetEvent('lusty94_butcher:server:GiveItems', function(args, amount)
    local args = tonumber(args)
    local src = source
    if args == 2 then
        amount = validAmount(amount)
        if not amount then return end
    elseif args ~= 1 then
        return
    end
    local Player = QBCore.Functions.GetPlayer(src)
    if Player then
        if args == 1 then
            addItem(src, 'butcherknife', 1)
        elseif args == 2 then
            addItem(src, 'foodpackaging', amount)
        end
    end
end)

--pluck chicken
RegisterNetEvent('lusty94_butcher:server:PluckChicken', function()
    local src = source
    if cooldownActive(src) then return end
    local Player = QBCore.Functions.GetPlayer(src)
    if Player then
        if exports.ox_inventory:CanCarryItem(src, 'pluckedchicken', 1) then
            addItem(src, 'pluckedchicken', 1)
        end
    end
end)



--process chicken
RegisterNetEvent('lusty94_butcher:server:ProcessChicken', function(amount)
    local src = source
    amount = validAmount(amount)
    if not amount then return end
    local Player = QBCore.Functions.GetPlayer(src)
    local requiredAmount = 1
    local returnAmount = 1
    if Player and consumeItems(src, {{item = 'pluckedchicken', amount = requiredAmount * amount}}) then
        addItem(src, 'processedchicken', returnAmount * amount)
    end
end)


--chicken breast
RegisterNetEvent('lusty94_butcher:server:ProcessChickenBreast', function(amount)
    local src = source
    amount = validAmount(amount)
    if not amount then return end
    local Player = QBCore.Functions.GetPlayer(src)
    local requiredAmount = 1
    local returnAmount = 2
    if Player and consumeItems(src,     {{item = 'processedchicken', amount = requiredAmount * amount}, {item = 'butcherknife', amount = 1, remove = false}}) then
        addItem(src, 'chickenbreast', returnAmount * amount)
    end
end)

--chicken thighs
RegisterNetEvent('lusty94_butcher:server:ProcessChickenThighs', function(amount)
    local src = source
    amount = validAmount(amount)
    if not amount then return end
    local Player = QBCore.Functions.GetPlayer(src)
    local requiredAmount = 1
    local returnAmount = 2
    if Player and consumeItems(src,     {{item = 'processedchicken', amount = requiredAmount * amount}, {item = 'butcherknife', amount = 1, remove = false}}) then
        addItem(src, 'chickenthighs', returnAmount * amount)
    end
end)

--chicken wings
RegisterNetEvent('lusty94_butcher:server:ProcessChickenWings', function(amount)
    local src = source
    amount = validAmount(amount)
    if not amount then return end
    local Player = QBCore.Functions.GetPlayer(src)
    local requiredAmount = 1
    local returnAmount = 2
    if Player and consumeItems(src,     {{item = 'processedchicken', amount = requiredAmount * amount}, {item = 'butcherknife', amount = 1, remove = false}}) then
        addItem(src, 'chickenwings', returnAmount * amount)
    end
end)

--chicken drumsticks
RegisterNetEvent('lusty94_butcher:server:ProcessChickenDrumSticks', function(amount)
    local src = source
    amount = validAmount(amount)
    if not amount then return end
    local Player = QBCore.Functions.GetPlayer(src)
    local requiredAmount = 1
    local returnAmount = 2
    if Player and consumeItems(src,     {{item = 'processedchicken', amount = requiredAmount * amount}, {item = 'butcherknife', amount = 1, remove = false}}) then
        addItem(src, 'chickendrumsticks', returnAmount * amount)
    end 
end)

--chicken legs
RegisterNetEvent('lusty94_butcher:server:ProcessChickenLegs', function(amount)
    local src = source
    amount = validAmount(amount)
    if not amount then return end
    local Player = QBCore.Functions.GetPlayer(src)
    local requiredAmount = 1
    local returnAmount = 2
    if Player and consumeItems(src,     {{item = 'processedchicken', amount = requiredAmount * amount}, {item = 'butcherknife', amount = 1, remove = false}}) then
        addItem(src, 'chickenlegs', returnAmount * amount)
    end 
end)




--chicken breast pack
RegisterNetEvent('lusty94_butcher:server:PackChickenBreast', function(amount)
    local src = source
    amount = validAmount(amount)
    if not amount then return end
    local Player = QBCore.Functions.GetPlayer(src)
    local requiredAmount = 1
    local returnAmount = 1
    if Player and consumeItems(src, {{item = 'chickenbreast', amount = requiredAmount * amount}, {item = 'foodpackaging', amount = requiredAmount * amount}}) then
        addItem(src, 'chickenbreastpack', returnAmount * amount)
    end 
end)

--chicken thighs pack
RegisterNetEvent('lusty94_butcher:server:PackChickenThighs', function(amount)
    local src = source
    amount = validAmount(amount)
    if not amount then return end
    local Player = QBCore.Functions.GetPlayer(src)
    local requiredAmount = 1
    local returnAmount = 1
    if Player and consumeItems(src, {{item = 'chickenthighs', amount = requiredAmount * amount}, {item = 'foodpackaging', amount = requiredAmount * amount}}) then
        addItem(src, 'chickenthighspack', returnAmount * amount)
    end 
end)

--chicken wings pack
RegisterNetEvent('lusty94_butcher:server:PackChickenWings', function(amount)
    local src = source
    amount = validAmount(amount)
    if not amount then return end
    local Player = QBCore.Functions.GetPlayer(src)
    local requiredAmount = 1
    local returnAmount = 1
    if Player and consumeItems(src, {{item = 'chickenwings', amount = requiredAmount * amount}, {item = 'foodpackaging', amount = requiredAmount * amount}}) then
        addItem(src, 'chickenwingspack', returnAmount * amount)
    end  
end)

--chicken drumsticks pack
RegisterNetEvent('lusty94_butcher:server:PackChickenDrumSticks', function(amount)
    local src = source
    amount = validAmount(amount)
    if not amount then return end
    local Player = QBCore.Functions.GetPlayer(src)
    local requiredAmount = 1
    local returnAmount = 1
    if Player and consumeItems(src, {{item = 'chickendrumsticks', amount = requiredAmount * amount}, {item = 'foodpackaging', amount = requiredAmount * amount}}) then
        addItem(src, 'chickendrumstickspack', returnAmount * amount)
    end 
end)

--chicken legs pack
RegisterNetEvent('lusty94_butcher:server:PackChickenLegs', function(amount)
    local src = source
    amount = validAmount(amount)
    if not amount then return end
    local Player = QBCore.Functions.GetPlayer(src)
    local requiredAmount = 1
    local returnAmount = 1
    if Player and consumeItems(src, {{item = 'chickenlegs', amount = requiredAmount * amount}, {item = 'foodpackaging', amount = requiredAmount * amount}}) then
        addItem(src, 'chickenlegspack', returnAmount * amount)
    end 
end)



---------------------------< SELLING >-------------------

--Sell chicken
RegisterNetEvent('lusty94_butcher:server:SellItems', function(item)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if Player then
        if item == 'chickenbreastpack' then
            local price = config.sellingItems.chickenBreast.price
            local itemName = Player.Functions.GetItemByName('chickenbreastpack')
            if itemName then
                local itemCount = itemName.amount
                exports.ox_inventory:RemoveItem(src, 'chickenbreastpack', itemCount)
                exports.qbx_core:AddMoney(src, 'cash', price * itemCount)
                exports.qbx_core:Notify(src, locale('butcher'), 'success', 5000, locale('earned', config.cashSymbol, price * itemCount))
            else
                exports.qbx_core:Notify(src, locale('butcher'), 'error', 5000, locale('nothing_to_sell'))
            end
        elseif item == 'chickenthighspack' then
            local price = config.sellingItems.chickenThighs.price
            local itemName = Player.Functions.GetItemByName('chickenthighspack')
            if itemName then
                local itemCount = itemName.amount
                exports.ox_inventory:RemoveItem(src, 'chickenthighspack', itemCount)
                exports.qbx_core:AddMoney(src, 'cash', price * itemCount)
                exports.qbx_core:Notify(src, locale('butcher'), 'success', 5000, locale('earned', config.cashSymbol, price * itemCount))
            else
                exports.qbx_core:Notify(src, locale('butcher'), 'error', 5000, locale('nothing_to_sell'))
            end
        elseif item == 'chickenwingspack' then
            local price = config.sellingItems.chickenWings.price
            local itemName = Player.Functions.GetItemByName('chickenwingspack')
            if itemName then
                local itemCount = itemName.amount
                exports.ox_inventory:RemoveItem(src, 'chickenwingspack', itemCount)
                exports.qbx_core:AddMoney(src, 'cash', price * itemCount)
                exports.qbx_core:Notify(src, locale('butcher'), 'success', 5000, locale('earned', config.cashSymbol, price * itemCount))
            else
                exports.qbx_core:Notify(src, locale('butcher'), 'error', 5000, locale('nothing_to_sell'))
            end
        elseif item == 'chickendrumstickspack' then
            local price = config.sellingItems.chickenDrumsticks.price
            local itemName = Player.Functions.GetItemByName('chickendrumstickspack')
            if itemName then
                local itemCount = itemName.amount
                exports.ox_inventory:RemoveItem(src, 'chickendrumstickspack', itemCount)
                exports.qbx_core:AddMoney(src, 'cash', price * itemCount)
                exports.qbx_core:Notify(src, locale('butcher'), 'success', 5000, locale('earned', config.cashSymbol, price * itemCount))
            else
                exports.qbx_core:Notify(src, locale('butcher'), 'error', 5000, locale('nothing_to_sell'))
            end
        elseif item == 'chickenlegspack' then
            local price = config.sellingItems.chickenLegs.price
            local itemName = Player.Functions.GetItemByName('chickenlegspack')
            if itemName then
                local itemCount = itemName.amount
                exports.ox_inventory:RemoveItem(src, 'chickenlegspack', itemCount)
                exports.qbx_core:AddMoney(src, 'cash', price * itemCount)
                exports.qbx_core:Notify(src, locale('butcher'), 'success', 5000, locale('earned', config.cashSymbol, price * itemCount))
            else
                exports.qbx_core:Notify(src, locale('butcher'), 'error', 5000, locale('nothing_to_sell'))
            end
        end
    end
end)
