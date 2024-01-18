local QBCore = exports['qb-core']:GetCoreObject()
local tablet = false

RegisterNetEvent('qb-fuel:client:OpenStationTerminal')
AddEventHandler('qb-fuel:client:OpenStationTerminal', function(station)
    ToggleTablet(true)
    SetNuiFocus(true, true)

    QBCore.Functions.TriggerCallback('qb-fuel:server:getStationFuelRequests', function(fuelRequests)
        QBCore.Functions.TriggerCallback('qb-fuel:server:GetStationData', function(tanks_tier, pump_price, stored_gas, balance)
            SendNUIMessage({
                key = "prepareUI",
                balance = balance,
                stationName = Config.stations[station.id].name,
                user = QBCore.Functions.GetPlayerData().charinfo.firstname.." "..QBCore.Functions.GetPlayerData().charinfo.lastname,
                levelPercentage = (stored_gas / Config.tanks_tiers[tanks_tier].capacity) * 100,
                liters_str = stored_gas .. " / " .. Config.tanks_tiers[tanks_tier].capacity.."L",
                currentTier = tanks_tier,
                nextTierCost = Config.tanks_tiers[tanks_tier + 1].price,
                pumpPrice = pump_price,
                fuelRequests = fuelRequests,
            })
        end)
    end, station.id)

    
    Citizen.Wait(1000)
    displayUI(true)
end)

function displayUI(bool)
    ToggleTablet(bool)
    SetNuiFocus(bool, bool)
    SendNUIMessage({
        key = "ui",
        value = bool,
    })
end

function animationAproach(coords)

    local ped = PlayerPedId()
    local pedCoords = GetEntityCoords(ped)
    local pedHeading = GetEntityHeading(ped)
    local npcCoords = coords

    while GetDistanceBetweenCoords(pedCoords.x, pedCoords.y, pedCoords.z, npcCoords.x, npcCoords.y, npcCoords.z, true) > 1.0 do
        TaskGoStraightToCoord(ped, npcCoords.x, npcCoords.y, npcCoords.z, 1.0, 1000, pedHeading, 0.5)
        Citizen.Wait(1)
        pedCoords = GetEntityCoords(ped)
    end

    TaskTurnPedToFaceCoord(ped, npcCoords.x, npcCoords.y, npcCoords.z, 1000)
end

RegisterNUICallback('logout', function(data, cb)
    displayUI(false)
    TriggerServerEvent('qb-fuel:server:changePumpPrice', data.pumpPrice)
end)

RegisterNUICallback('upgradeTanks', function(data, cb)
    displayUI(false)
    TriggerServerEvent('qb-fuel:server:upgradeTanks')
end)

RegisterNUICallback('cancelFuelRequest', function(data, cb)
    TriggerServerEvent('qb-fuel:server:cancelRequest', data.requestId)
end)

RegisterNUICallback('requestFuel', function(data, cb)
    TriggerServerEvent('qb-fuel:server:requestFuel', data.budget, data.liters)
end)

RegisterNUICallback('withdrawBalance', function(data, cb)
    TriggerServerEvent('qb-fuel:server:withdrawBalance')
end)

RegisterNetEvent('qb-fuel:client:refreshFuelRequests')
AddEventHandler('qb-fuel:client:refreshFuelRequests', function(fuelRequests, budget, liters)
    print("GETS HERE")
    QBCore.Functions.Notify("You have requested "..liters.."L of fuel for $"..budget, "success")

    SendNUIMessage({
        key = "refreshFuelRequests",
        fuelRequests = fuelRequests,
    })
end)

--====================================================================================

local tabletDict = "amb@code_human_in_bus_passenger_idles@female@tablet@base"
local tabletAnim = "base"
local tabletProp = "prop_cs_tablet"
local tabletBone = 60309
local tabletOffset = vector3(0.03, 0.002, -0.0)
local tabletRot = vector3(10.0, 160.0, 0.0)

function ToggleTablet(toggle)
    if toggle and not tablet then
        tablet = true

        Citizen.CreateThread(function()
            RequestAnimDict(tabletDict)

            while not HasAnimDictLoaded(tabletDict) do
                Citizen.Wait(150)
            end

            RequestModel(tabletProp)

            while not HasModelLoaded(tabletProp) do
                Citizen.Wait(150)
            end

            local playerPed = PlayerPedId()
            local tabletObj = CreateObject(tabletProp, 0.0, 0.0, 0.0, true, true, false)
            local tabletBoneIndex = GetPedBoneIndex(playerPed, tabletBone)

            SetCurrentPedWeapon(playerPed, 'weapon_unarmed', true)
            AttachEntityToEntity(tabletObj, playerPed, tabletBoneIndex, tabletOffset.x, tabletOffset.y, tabletOffset.z, tabletRot.x, tabletRot.y, tabletRot.z, true, false, false, false, 2, true)
            SetModelAsNoLongerNeeded(tabletProp)

            while tablet do
                Citizen.Wait(100)
                playerPed = PlayerPedId()

                if not IsEntityPlayingAnim(playerPed, tabletDict, tabletAnim, 3) then
                    TaskPlayAnim(playerPed, tabletDict, tabletAnim, 3.0, 3.0, -1, 49, 0, 0, 0, 0)
                end
            end

            ClearPedSecondaryTask(playerPed)

            Citizen.Wait(450)

            DetachEntity(tabletObj, true, false)
            DeleteEntity(tabletObj)
        end)
    elseif not toggle and tablet then
        tablet = false
    end
end