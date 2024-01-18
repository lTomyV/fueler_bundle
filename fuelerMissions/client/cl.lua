local QBCore = exports['qb-core']:GetCoreObject()

local missionStatus = 0
--[[
    missionStatus = 0 -> No mission
    missionStatus = 1 -> Delivery started
    missionStatus = 2 -> Delivery finished
]]

rentedTruck = false

--================================================================================================
--======================================== START MISSION ==========================================
--================================================================================================
Citizen.CreateThread(function()
    while true do
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)
        local distance = #(coords - vector3(Config.startMissionNPC.coords.x, Config.startMissionNPC.coords.y, Config.startMissionNPC.coords.z))
        if distance < 4.0 then
            if not rentedTruck then
                DrawText3D(Config.startMissionNPC.coords.x, Config.startMissionNPC.coords.y, Config.startMissionNPC.coords.z+1, Config.startMissionNPC.text)
                if IsControlJustReleased(0, 38) then
                    -- Check if the player job is == Config.job
                    local Player = QBCore.Functions.GetPlayerData()
                    local PlayerJob = Player.job.name

                    if (PlayerJob == Config.job.name and Config.job.requiered) or (not Config.job.requiered) then
                        TriggerEvent('qb-fuel:client:StartMission', true)
                    else
                        QBCore.Functions.Notify('You dont have the requiered job', 'error')
                    end

                    
                end
            else
                DrawText3D(Config.startMissionNPC.coords.x, Config.startMissionNPC.coords.y, Config.startMissionNPC.coords.z+1, Config.messages.returnTruck)
                if IsControlJustReleased(0, 38) then
                    TriggerEvent('qb-fuel:client:StartMission', false)
                end
            end
            
        end

        -- Distance to the oil extraction point
        local distanceEO = #(coords - Config.extractOil.coords)
        if distanceEO < 10.0 then
            DrawText3D(Config.extractOil.coords.x, Config.extractOil.coords.y, Config.extractOil.coords.z+3, Config.extractOil.text)
            if IsControlJustReleased(0, 38) then
                TriggerEvent('qb-fuel:client:ExtractOil')
            end
        end

        -- Distance to the oil refinery point
        local distanceRO = #(coords - Config.refineOil.coords)
        if distanceRO < 2.0 then
            DrawText3D(Config.refineOil.coords.x, Config.refineOil.coords.y, Config.refineOil.coords.z+3, Config.refineOil.text)
            if IsControlJustReleased(0, 38) then
                TriggerEvent('qb-fuel:client:RefineOil')
            end
        end

        local distanceFR = #(coords - vector3(Config.fuelRequestsNPC.coords.x, Config.fuelRequestsNPC.coords.y, Config.fuelRequestsNPC.coords.z))
        if distanceFR < 2.0 then
            DrawText3D(Config.fuelRequestsNPC.coords.x, Config.fuelRequestsNPC.coords.y, Config.fuelRequestsNPC.coords.z+1, Config.fuelRequestsNPC.text)
            if IsControlJustReleased(0, 38) then
                TriggerEvent('qb-fuel:client:openRequestsMenu')
            end
        end

        Citizen.Wait(1)
    end
end)

--================================================================================================
--======================================== SPAWN NPC =============================================
--================================================================================================
AddEventHandler('onClientMapStart', function()
    spawnNPCs()
end)

AddEventHandler('onResourceStart', function(resourceName)
    if (GetCurrentResourceName() ~= resourceName) then
      return
    end
    spawnNPCs()
end)

function spawnNPCs()
    local model = GetHashKey(Config.startMissionNPC.model)
    RequestModel(model)
    while not HasModelLoaded(model) do
        Wait(1)
    end
    local ped = CreatePed(4, model, Config.startMissionNPC.coords.x, Config.startMissionNPC.coords.y, Config.startMissionNPC.coords.z-1, Config.startMissionNPC.coords.h, false, true)
    SetEntityHeading(ped, Config.startMissionNPC.coords.h)
    FreezeEntityPosition(ped, true)
    SetEntityInvincible(ped, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    SetModelAsNoLongerNeeded(model)

    local model2 = GetHashKey(Config.startMissionNPC.model)
    RequestModel(model2)
    while not HasModelLoaded(model2) do
        Wait(1)
    end
    local ped2 = CreatePed(4, model2, Config.fuelRequestsNPC.coords.x, Config.fuelRequestsNPC.coords.y, Config.fuelRequestsNPC.coords.z-1, Config.startMissionNPC.coords.h, false, true)
    SetEntityHeading(ped2, Config.fuelRequestsNPC.coords.h)
    FreezeEntityPosition(ped2, true)
    SetEntityInvincible(ped2, true)
    SetBlockingOfNonTemporaryEvents(ped2, true)
    SetModelAsNoLongerNeeded(model2)

    -- 1. Start mission
    local blipRentTruck = AddBlipForCoord(Config.startMissionNPC.coords.x, Config.startMissionNPC.coords.y, Config.startMissionNPC.coords.z)
    SetBlipSprite(blipRentTruck, Config.blips.rentTruck.sprite)
    SetBlipDisplay(blipRentTruck, 4)
    SetBlipScale(blipRentTruck, Config.blips.rentTruck.scale)
    SetBlipColour(blipRentTruck, Config.blips.rentTruck.color)
    SetBlipAsShortRange(blipRentTruck, true)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString(Config.blips.rentTruck.name)
    EndTextCommandSetBlipName(blipRentTruck)

    -- 2. Fuel requests
    local blipFuelRequests = AddBlipForCoord(Config.fuelRequestsNPC.coords.x, Config.fuelRequestsNPC.coords.y, Config.fuelRequestsNPC.coords.z)
    SetBlipSprite(blipFuelRequests, Config.blips.fuelRequests.sprite)
    SetBlipDisplay(blipFuelRequests, 4)
    SetBlipScale(blipFuelRequests, Config.blips.fuelRequests.scale)
    SetBlipColour(blipFuelRequests, Config.blips.fuelRequests.color)
    SetBlipAsShortRange(blipFuelRequests, true)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString(Config.blips.fuelRequests.name)
    EndTextCommandSetBlipName(blipFuelRequests)

    -- 3. Oil extraction
    local blipExtractOil = AddBlipForCoord(Config.extractOil.coords.x, Config.extractOil.coords.y, Config.extractOil.coords.z)
    SetBlipSprite(blipExtractOil, Config.blips.extractOil.sprite)
    SetBlipDisplay(blipExtractOil, 4)
    SetBlipScale(blipExtractOil, Config.blips.extractOil.scale)
    SetBlipColour(blipExtractOil, Config.blips.extractOil.color)
    SetBlipAsShortRange(blipExtractOil, true)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString(Config.blips.extractOil.name)
    EndTextCommandSetBlipName(blipExtractOil)

    -- 4. Oil refinery
    local blipRefineOil = AddBlipForCoord(Config.refineOil.coords.x, Config.refineOil.coords.y, Config.refineOil.coords.z)
    SetBlipSprite(blipRefineOil, Config.blips.refineOil.sprite)
    SetBlipDisplay(blipRefineOil, 4)
    SetBlipScale(blipRefineOil, Config.blips.refineOil.scale)
    SetBlipColour(blipRefineOil, Config.blips.refineOil.color)
    SetBlipAsShortRange(blipRefineOil, true)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString(Config.blips.refineOil.name)
    EndTextCommandSetBlipName(blipRefineOil)
end

function DrawText3D(x, y, z, text)
    local onScreen,_x,_y=World3dToScreen2d(x, y, z)
    local px,py,pz=table.unpack(GetGameplayCamCoords())
    
    SetTextScale(0.35, 0.35)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextColour(255, 255, 255, 215)
    SetTextEntry("STRING")
    SetTextCentre(1)
    SetTextOutline(1)
    AddTextComponentString(text)
    DrawText(_x,_y)
end

function startTimer(id)
    missionStatus = 1
    Citizen.CreateThread(function()
        Citizen.Wait(Config.deliverFuel.minutes * 60000)
        if (missionStatus == 1) then
            TriggerServerEvent('qb-fuel:server:MissionTimeUp', id)
            missionStatus = 0
        end
    end)
end

function startPropListener(Dcoords, reqId)
    local deliveryCoords = Dcoords

    local blip = AddBlipForCoord(deliveryCoords.x, deliveryCoords.y, deliveryCoords.z)
    SetBlipSprite(blip, 592)
    SetBlipDisplay(blip, 4)
    SetBlipScale(blip, 1.0)
    SetBlipColour(blip, 28)
    SetBlipAsShortRange(blip, true)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString('Delivery point')
    EndTextCommandSetBlipName(blip)
    SetBlipRoute(blip, true)

    -- Create the prop
    local model = GetHashKey(Config.deliverFuel.prop)
    RequestModel(model)
    while not HasModelLoaded(model) do
        Wait(1)
    end
    local prop = CreateObject(model, deliveryCoords.x, deliveryCoords.y, deliveryCoords.z-0.2, true, true, true)
    SetEntityHeading(prop, deliveryCoords.h)
    FreezeEntityPosition(prop, true)
    SetEntityInvincible(prop, true)
    SetBlockingOfNonTemporaryEvents(prop, true)
    SetModelAsNoLongerNeeded(model)

    Citizen.CreateThread(function()
        while true do
            if missionStatus == 0 then
                DeleteObject(prop)
                break
            end
            Citizen.Wait(1)
            local ped = PlayerPedId()
            local coords = GetEntityCoords(ped)
            local distance = #(coords - vector3(deliveryCoords.x, deliveryCoords.y, deliveryCoords.z))
            if distance < 2.0 then
                DrawText3D(deliveryCoords.x, deliveryCoords.y, deliveryCoords.z+1, Config.deliverFuel.text)
                if IsControlJustReleased(0, 38) then
                    -- Delete the blip
                    RemoveBlip(blip)
                    local coords = GetEntityCoords(PlayerPedId())
                    local closestVehicle, distance = QBCore.Functions.GetClosestVehicle(coords)

                    if GetEntityModel(closestVehicle) == GetHashKey(Config.startMissionNPC.vehicle) and distance < 4 then
                        animationDeliver(deliveryCoords, reqId)
                    else
                        QBCore.Functions.Notify(Config.messages.not_in_truck, 'error')
                    end
                end
            end
        end
    end)
end

function animationDeliver(deliveryCoords, reqId)
    local ped = PlayerPedId()
    RequestAnimDict("weapon@w_sp_jerrycan")
    while not HasAnimDictLoaded("weapon@w_sp_jerrycan") do
        Citizen.Wait(1)
    end
    TaskPlayAnim(ped, "weapon@w_sp_jerrycan", "fire", 8.0, 1.0, -1, 49, 0, 0, 0, 0)
    -- Attach a prop_hose_nozzle in players hand
    -- Attach a prop_hose_nozzle in player's hand
    local propModel = GetHashKey("prop_hose_nozzle")
    RequestModel(propModel)
    while not HasModelLoaded(propModel) do
        Citizen.Wait(1)
    end
    local boneIndex = GetPedBoneIndex(ped, 57005) -- Right hand bone index
    local prop = CreateObject(propModel, 0.0, 0.0, 0.0, true, true, false)
    AttachEntityToEntity(prop, ped, boneIndex, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, false, false, false, false, 2, true)
    
    FreezeEntityPosition(PlayerPedId(), true)
    Citizen.Wait(7000)
    ClearPedTasks(ped)
    FreezeEntityPosition(PlayerPedId(), false)
    Citizen.Wait(1000)
    DeleteObject(prop)

    missionStatus = 0
    TriggerServerEvent('qb-fuel:server:unloadTruck', reqId)
end

function hasEnoughItems(amount)
    local hasEnoughItems = nil

    if QBCore.Functions.HasItem(Config.refineOil.item) then
        QBCore.Functions.TriggerCallback('qb-fuel:server:hasEnoughItems', function(result)
            hasEnoughItems = result
        end, amount)

        while hasEnoughItems == nil do
            Citizen.Wait(100)
        end
    
        return hasEnoughItems
    else
        return false
    end
end