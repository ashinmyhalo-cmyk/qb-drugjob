local QBCore = exports['qb-core']:GetCoreObject()
local jobName = Config.JobName
local onDuty = false
local inCraftingMenu = false
local npcPeds = {}

-- Load NPC models
local function loadNpcModel(modelName)
    local model = GetHashKey(modelName)
    RequestModel(model)
    while not HasModelLoaded(model) do
        Wait(100)
    end
    return model
end

-- Create NPC at sell location
local function createNpc(location)
    local model = loadNpcModel(location.npcModel)
    local npc = CreatePed(4, model, location.coords.x, location.coords.y, location.coords.z, location.heading, true, false)
    SetBlockingOfNonTemporaryEvents(npc, true)
    TaskStartScenarioInPlace(npc, "WORLD_HUMAN_MOBILE_FILM_SHOCKING", 0, true)
    table.insert(npcPeds, npc)
    return npc
end

-- Create all NPCs and blips
local function initializeJob()
    -- Create start location blip
    local startBlip = AddBlipForCoord(Config.StartLocation.coords)
    SetBlipSprite(startBlip, Config.BlipSettings.startLocation.sprite)
    SetBlipDisplay(startBlip, 4)
    SetBlipScale(startBlip, Config.BlipSettings.startLocation.scale)
    SetBlipColor(startBlip, Config.BlipSettings.startLocation.color)
    AddTextComponentString("Drug Dealer - Clock In/Out")
    SetBlipName(startBlip)
    
    -- Create sell location NPCs and blips
    for _, location in ipairs(Config.SellLocations) do
        createNpc(location)
        
        local blip = AddBlipForCoord(location.coords)
        SetBlipSprite(blip, Config.BlipSettings.sellLocation.sprite)
        SetBlipDisplay(blip, 4)
        SetBlipScale(blip, Config.BlipSettings.sellLocation.scale)
        SetBlipColor(blip, Config.BlipSettings.sellLocation.color)
        AddTextComponentString(location.label .. " - Sell Drugs")
        SetBlipName(blip)
    end
    
    -- Create crafting location blip
    local craftBlip = AddBlipForCoord(Config.CraftingLocation.coords)
    SetBlipSprite(craftBlip, Config.BlipSettings.craftingLocation.sprite)
    SetBlipDisplay(craftBlip, 4)
    SetBlipScale(craftBlip, Config.BlipSettings.craftingLocation.scale)
    SetBlipColor(craftBlip, Config.BlipSettings.craftingLocation.color)
    AddTextComponentString("Drug Lab - Crafting")
    SetBlipName(craftBlip)
    
    TriggerEvent('QBCore:Notify', 'Drug Dealer job loaded!', 'info')
end

-- Clock in/out
local function toggleDuty()
    local ped = PlayerPedId()
    if GetDistanceBetweenCoords(GetEntityCoords(ped), Config.StartLocation.coords, true) < Config.StartLocation.range then
        if onDuty then
            TriggerServerEvent('qb-drugjob:server:clockOut')
            onDuty = false
        else
            TriggerServerEvent('qb-drugjob:server:clockIn')
            onDuty = true
        end
    else
        TriggerEvent('QBCore:Notify', 'You are too far away!', 'error')
    end
end

-- Sell drug menu
local function openSellMenu()
    local options = {}
    for drugType, drugConfig in pairs(Config.Drugs) do
        table.insert(options, {
            title = drugConfig.label .. " - $" .. drugConfig.price,
            description = "Click to sell",
            icon = "fas fa-pills",
            onClick = function()
                sellDrug(drugType, 1)
            end
        })
    end
    
    local dialog = exports['qb-input']:ShowInput({
        header = "Select Drug Amount",
        rows = {
            {
                type = "number",
                isRequired = true,
                name = "amount",
                label = "Amount to sell (1-50)",
                value = "1"
            }
        }
    })
    
    if dialog then
        for drugType, _ in pairs(Config.Drugs) do
            if tonumber(dialog.amount) and tonumber(dialog.amount) > 0 then
                sellDrug(drugType, tonumber(dialog.amount))
                break
            end
        end
    end
end

-- Sell drug function
local function sellDrug(drugType, amount)
    if not onDuty then
        TriggerEvent('QBCore:Notify', 'You are not on duty!', 'error')
        return
    end
    
    if amount <= 0 or amount > 50 then
        TriggerEvent('QBCore:Notify', 'Invalid amount!', 'error')
        return
    end
    
    local ped = PlayerPedId()
    TriggerEvent('QBCore:Notify', 'Selling ' .. drugType .. '...', 'info')
    TaskStartScenarioInPlace(ped, "WORLD_HUMAN_DRUG_DEALER_HARD", 0, true)
    Wait(2000)
    ClearPedTasks(ped)
    
    TriggerServerEvent('qb-drugjob:server:sellDrug', drugType, amount)
end

-- Crafting menu
local function openCraftingMenu()
    if not onDuty then
        TriggerEvent('QBCore:Notify', 'You are not on duty!', 'error')
        return
    end
    
    local options = {}
    for _, recipe in ipairs(Config.CraftingRecipes) do
        table.insert(options, {
            title = recipe.label,
            description = "Craft " .. recipe.label,
            icon = "fas fa-flask",
            onClick = function()
                craftDrug(recipe.name, recipe.label, recipe.duration)
            end
        })
    end
    
    TriggerEvent('QBCore:Notify', 'Open crafting menu - Select option', 'info')
end

-- Craft drug function
local function craftDrug(recipeName, recipeLabel, duration)
    local ped = PlayerPedId()
    TriggerEvent('QBCore:Notify', 'Crafting ' .. recipeLabel .. '...', 'info')
    TaskStartScenarioInPlace(ped, "WORLD_HUMAN_MOBILE_FILM_SHOCKING", 0, true)
    Wait(duration)
    ClearPedTasks(ped)
    
    TriggerServerEvent('qb-drugjob:server:craftDrug', recipeName)
end

-- Main loop
Citizen.CreateThread(function()
    Wait(500)
    initializeJob()
end)

-- Interaction loop
Citizen.CreateThread(function()
    while true do
        Wait(0)
        local ped = PlayerPedId()
        local playerCoords = GetEntityCoords(ped)
        
        -- Start location
        if GetDistanceBetweenCoords(playerCoords, Config.StartLocation.coords, true) < 2.0 then
            BeginTextCommandDisplayHelp("STRING")
            AddTextComponentString("Press ~INPUT_CONTEXT~ to " .. (onDuty and "clock out" or "clock in"))
            EndTextCommandDisplayHelp(0)
            
            if IsControlJustReleased(0, 38) then
                toggleDuty()
            end
        end
        
        -- Sell locations
        if onDuty then
            for _, location in ipairs(Config.SellLocations) do
                if GetDistanceBetweenCoords(playerCoords, location.coords, true) < location.range then
                    BeginTextCommandDisplayHelp("STRING")
                    AddTextComponentString("Press ~INPUT_CONTEXT~ to sell drugs")
                    EndTextCommandDisplayHelp(0)
                    
                    if IsControlJustReleased(0, 38) then
                        openSellMenu()
                    end
                    break
                end
            end
            
            -- Crafting location
            if GetDistanceBetweenCoords(playerCoords, Config.CraftingLocation.coords, true) < Config.CraftingLocation.range then
                BeginTextCommandDisplayHelp("STRING")
                AddTextComponentString("Press ~INPUT_CONTEXT~ to craft drugs")
                EndTextCommandDisplayHelp(0)
                
                if IsControlJustReleased(0, 38) then
                    openCraftingMenu()
                end
            end
        end
    end
end)

-- Display employees event
RegisterNetEvent('qb-drugjob:client:displayEmployees')
AddEventHandler('qb-drugjob:client:displayEmployees', function(employees)
    local employeeList = "^2=== DRUG DEALER CREW ===^7\n\n"
    for _, emp in ipairs(employees) do
        local status = emp.onduty and "^2ON DUTY^7" or "^1OFF DUTY^7"
        employeeList = employeeList .. emp.name .. " - " .. emp.grade .. " - " .. status .. "\n"
    end
    TriggerEvent('QBCore:Notify', employeeList, 'info')
end)

-- Boss command
RegisterCommand('drugsec', function(source, args, rawCommand)
    TriggerServerEvent('qb-drugjob:server:getEmployees')
end)