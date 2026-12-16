local Ascend = exports['ascend-base']:GetCoreObject({ 'Functions' })
local sharedItems = exports['ascend-base']:GetShared('Items')
local currentDivingArea = math.random(1, #Config.CoralLocations)
local AvailableCorals = {}

-- Functions

local function getItemPrice(amount, price)
    for k, v in pairs(Config.BonusTiers) do
        local modifier = #Config.BonusTiers == k and amount >= v.minAmount or amount >= v.minAmount and amount <= v.maxAmount
        if modifier then
            local percent = math.random(v.minBonus, v.maxBonus) / 100
            local bonus = price * percent
            price = price + bonus
            price = math.ceil(price)
        end
    end
    return price
end

local function hasCoral(src)
    local Player = exports['ascend-base']:GetPlayer(src)
    AvailableCorals = {}
    for _, v in pairs(Config.CoralTypes) do
        local item = Player.GetItemByName(v.item)
        if item then AvailableCorals[#AvailableCorals + 1] = v end
    end
    return next(AvailableCorals)
end

-- Events

RegisterNetEvent('ascend-diving:server:CallCops', function(coords)
    for _, Player in pairs(Ascend.Functions.GetQBPlayers()) do
        if Player then
            if Player.PlayerData.job.type == 'leo' and Player.PlayerData.job.onduty then
                local msg = Lang:t('info.cop_msg')
                TriggerClientEvent('ascend-diving:client:CallCops', Player.PlayerData.source, coords, msg)
                local alertData = {
                    title = Lang:t('info.cop_title'),
                    coords = coords,
                    description = msg
                }
                TriggerClientEvent('ascend-phone:client:addPoliceAlert', -1, alertData)
            end
        end
    end
end)

RegisterNetEvent('ascend-diving:server:SellCorals', function()
    local src = source
    local Player = exports['ascend-base']:GetPlayer(src)
    if not Player then return end
    if hasCoral(src) then
        for _, v in pairs(AvailableCorals) do
            local item = Player.GetItemByName(v.item)
            local price = item.amount * v.price
            local reward = getItemPrice(item.amount, price)
            exports['ascend-inventory']:RemoveItem(src, item.name, item.amount, false, 'ascend-diving:server:SellCorals')
            Player.AddMoney('cash', reward, 'ascend-diving:server:SellCorals')
            TriggerClientEvent('ascend-inventory:client:ItemBox', src, sharedItems[item.name], 'remove')
        end
    else
        TriggerClientEvent('Ascend:Notify', src, Lang:t('error.no_coral'), 'error')
    end
end)

RegisterNetEvent('ascend-diving:server:TakeCoral', function(area, coral, bool)
    local src = source
    local Player = exports['ascend-base']:GetPlayer(src)
    if not Player then return end
    local coralType = math.random(1, #Config.CoralTypes)
    local amount = math.random(1, Config.CoralTypes[coralType].maxAmount)
    local ItemData = sharedItems[Config.CoralTypes[coralType].item]

    if amount > 1 then
        for _ = 1, amount, 1 do
            exports['ascend-inventory']:AddItem(src, ItemData['name'], 1, false, false, 'ascend-diving:server:TakeCoral')
            TriggerClientEvent('ascend-inventory:client:ItemBox', src, ItemData, 'add')
            Wait(250)
        end
    else
        exports['ascend-inventory']:AddItem(src, ItemData['name'], amount, false, false, 'ascend-diving:server:TakeCoral')
        TriggerClientEvent('ascend-inventory:client:ItemBox', src, ItemData, 'add')
    end

    if (Config.CoralLocations[area].TotalCoral - 1) == 0 then
        for _, v in pairs(Config.CoralLocations[currentDivingArea].coords.Coral) do
            v.PickedUp = false
        end

        Config.CoralLocations[currentDivingArea].TotalCoral = Config.CoralLocations[currentDivingArea].DefaultCoral
        local newLocation = math.random(1, #Config.CoralLocations)
        while newLocation == currentDivingArea do
            Wait(0)
            newLocation = math.random(1, #Config.CoralLocations)
        end
        currentDivingArea = newLocation
        TriggerClientEvent('ascend-diving:client:NewLocations', -1)
    else
        Config.CoralLocations[area].coords.Coral[coral].PickedUp = bool
        Config.CoralLocations[area].TotalCoral = Config.CoralLocations[area].TotalCoral - 1
    end
    TriggerClientEvent('ascend-diving:client:UpdateCoral', -1, area, coral, bool)
end)

RegisterNetEvent('ascend-diving:server:removeItemAfterFill', function()
    local src = source
    exports['ascend-inventory']:RemoveItem(src, 'diving_fill', 1, false, 'ascend-diving:server:removeItemAfterFill')
    TriggerClientEvent('ascend-inventory:client:ItemBox', src, sharedItems['diving_fill'], 'remove')
end)

-- Callbacks

Ascend.Functions.CreateCallback('ascend-diving:server:GetDivingConfig', function(_, cb)
    cb(Config.CoralLocations, currentDivingArea)
end)

-- Items

Ascend.Functions.CreateUseableItem('diving_gear', function(source)
    TriggerClientEvent('ascend-diving:client:UseGear', source)
end)

Ascend.Functions.CreateUseableItem('diving_fill', function(source)
    TriggerClientEvent('ascend-diving:client:SetOxygenLevel', source)
end)
