local QBCore = exports['qb-core']:GetCoreObject()
local jobName = Config.JobName
local activeSales = {}

-- Register job on startup
RegisterServerEvent('qb-drugjob:server:registerJob')
AddEventHandler('qb-drugjob:server:registerJob', function()
    local jobExists = MySQL.single.await('SELECT * FROM jobs WHERE name = ?', {jobName})
    if not jobExists then
        MySQL.insert.await('INSERT INTO jobs (name, label) VALUES (?, ?)', {jobName, Config.JobLabel})
        MySQL.insert.await('INSERT INTO job_grades (job_name, grade, name, payment, isboss) VALUES (?, ?, ?, ?, ?)', 
            {jobName, 0, 'Dealer', 500, 0})
        MySQL.insert.await('INSERT INTO job_grades (job_name, grade, name, payment, isboss) VALUES (?, ?, ?, ?, ?)', 
            {jobName, 1, 'Boss', 600, 1})
        print("^2Drug Dealer job registered successfully^7")
    end
end)

-- Clock In
RegisterServerEvent('qb-drugjob:server:clockIn')
AddEventHandler('qb-drugjob:server:clockIn', function()
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    
    if Player.PlayerData.job.name == jobName then
        Player.Functions.SetJobDuty(true)
        TriggerClientEvent('QBCore:Notify', src, 'You clocked in as a Drug Dealer!', 'success')
        print("^3Player " .. Player.PlayerData.name .. " clocked in as Drug Dealer^7")
    end
end)

-- Clock Out
RegisterServerEvent('qb-drugjob:server:clockOut')
AddEventHandler('qb-drugjob:server:clockOut', function()
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    
    if Player.PlayerData.job.name == jobName then
        Player.Functions.SetJobDuty(false)
        TriggerClientEvent('QBCore:Notify', src, 'You clocked out!', 'error')
    end
end)

-- Sell drug
RegisterServerEvent('qb-drugjob:server:sellDrug')
AddEventHandler('qb-drugjob:server:sellDrug', function(drugType, amount)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    
    if not Player.PlayerData.job.name == jobName then
        TriggerClientEvent('QBCore:Notify', src, 'You are not a drug dealer!', 'error')
        return
    end
    
    if not Config.Drugs[drugType] then
        TriggerClientEvent('QBCore:Notify', src, 'Invalid drug type!', 'error')
        return
    end
    
    local drugConfig = Config.Drugs[drugType]
    local playerItem = Player.Functions.GetItemByName(drugType)
    
    if not playerItem or playerItem.amount < amount then
        TriggerClientEvent('QBCore:Notify', src, 'You don\'t have enough ' .. drugConfig.label .. '!', 'error')
        return
    end
    
    -- Remove drug from inventory
    Player.Functions.RemoveItem(drugType, amount)
    
    -- Calculate payment
    local payment = drugConfig.price * amount
    Player.Functions.AddMoney('cash', payment)
    
    -- Police alert chance
    if Config.PoliceAlert.enabled and math.random(0, 100) / 100 < drugConfig.police_alert_chance then
        TriggerEvent('qb-drugjob:server:policeAlert', src, drugType, Player.PlayerData.name)
    end
    
    TriggerClientEvent('QBCore:Notify', src, 'Sold ' .. amount .. 'x ' .. drugConfig.label .. ' for $' .. payment, 'success')
    print("^3Player " .. Player.PlayerData.name .. " sold " .. amount .. " " .. drugType .. " for $" .. payment .. "^7")
end)

-- Police alert
RegisterServerEvent('qb-drugjob:server:policeAlert')
AddEventHandler('qb-drugjob:server:policeAlert', function(dealerId, drugType, dealerName)
    local policeOnline = 0
    local players = QBCore.Functions.GetPlayers()
    
    for _, playerId in ipairs(players) do
        local Player = QBCore.Functions.GetPlayer(playerId)
        if Player.PlayerData.job.name == Config.PoliceAlert.job then
            policeOnline = policeOnline + 1
            TriggerClientEvent('QBCore:Notify', playerId, 'Drug deal detected! ' .. dealerName .. ' is selling ' .. drugType, 'error')
        end
    end
    
    if policeOnline >= Config.PoliceAlert.minOfficersNeeded then
        print("^1Police Alert: " .. dealerName .. " selling drugs^7")
    end
end)

-- Craft drug
RegisterServerEvent('qb-drugjob:server:craftDrug')
AddEventHandler('qb-drugjob:server:craftDrug', function(recipeName)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    
    if Player.PlayerData.job.name ~= jobName then
        TriggerClientEvent('QBCore:Notify', src, 'You are not a drug dealer!', 'error')
        return
    end
    
    local recipe = nil
    for _, r in ipairs(Config.CraftingRecipes) do
        if r.name == recipeName then
            recipe = r
            break
        end
    end
    
    if not recipe then
        TriggerClientEvent('QBCore:Notify', src, 'Recipe not found!', 'error')
        return
    end
    
    -- Check ingredients
    for _, ingredient in ipairs(recipe.ingredients) do
        local hasItem = Player.Functions.GetItemByName(ingredient.item)
        if not hasItem or hasItem.amount < ingredient.amount then
            TriggerClientEvent('QBCore:Notify', src, 'Missing ingredients for ' .. recipe.label .. '!', 'error')
            return
        end
    end
    
    -- Remove ingredients
    for _, ingredient in ipairs(recipe.ingredients) do
        Player.Functions.RemoveItem(ingredient.item, ingredient.amount)
    end
    
    -- Add crafted drug
    Player.Functions.AddItem(recipe.name, recipe.output)
    
    TriggerClientEvent('QBCore:Notify', src, 'Crafted ' .. recipe.label .. '!', 'success')
    print("^3Player " .. Player.PlayerData.name .. " crafted " .. recipe.label .. "^7")
end)

-- Boss menu - Get employees
RegisterServerEvent('qb-drugjob:server:getEmployees')
AddEventHandler('qb-drugjob:server:getEmployees', function()
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    
    if Player.PlayerData.job.name ~= jobName or Player.PlayerData.job.grade.level < 1 then
        TriggerClientEvent('QBCore:Notify', src, 'You are not authorized!', 'error')
        return
    end
    
    local players = QBCore.Functions.GetPlayers()
    local employees = {}
    
    for _, playerId in ipairs(players) do
        local TargetPlayer = QBCore.Functions.GetPlayer(playerId)
        if TargetPlayer.PlayerData.job.name == jobName then
            table.insert(employees, {
                id = playerId,
                name = TargetPlayer.PlayerData.name,
                grade = TargetPlayer.PlayerData.job.grade.name,
                onduty = TargetPlayer.PlayerData.job.onduty
            })
        end
    end
    
    TriggerClientEvent('qb-drugjob:client:displayEmployees', src, employees)
end)

-- Register job on resource start
TriggerEvent('qb-drugjob:server:registerJob')