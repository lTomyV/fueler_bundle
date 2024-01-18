local QBCore = exports['qb-core']:GetCoreObject()

RegisterNetEvent('qb-fuel:client:StartMission')
AddEventHandler('qb-fuel:client:StartMission', function(bool)
    rentedTruck = bool
    local model = Config.startMissionNPC.vehicle
    if bool then
        -- Check if the player has the Config.startMissionNPC.rentTruckCost cash

        if QBCore.Functions.GetPlayerData().money.cash < Config.startMissionNPC.rentTruckCost then
            QBCore.Functions.Notify(Config.messages.not_enough_cash, 'error')
            return
        else
            TriggerServerEvent('qb-fuel:server:RentTruck', true)
            local vehCoords = Config.startMissionNPC.vehCoords
    
            QBCore.Functions.SpawnVehicle(model, function(veh)
                SetEntityHeading(veh, vehCoords.h)
                exports['LegacyFuel']:SetFuel(veh, 100.0)
                TaskWarpPedIntoVehicle(PlayerPedId(), veh, -1)
                TriggerEvent("vehiclekeys:client:SetOwner", QBCore.Functions.GetPlate(veh))
                SetVehicleEngineOn(veh, true, true)
                -- Set the livery 3
                SetVehicleLivery(veh, 2)
                -- Make it dark blue
                SetVehicleColours(veh, 62, 62)
            end, vector3(vehCoords.x, vehCoords.y, vehCoords.z), true)

            QBCore.Functions.Notify('You rented a truck for $'..Config.startMissionNPC.rentTruckCost, 'success')
        end
    else
        local veh = GetVehiclePedIsIn(PlayerPedId(), false)
        if GetEntityModel(veh) == GetHashKey(model) then
            QBCore.Functions.DeleteVehicle(veh)
            QBCore.Functions.Notify(Config.messages.returned_truck, 'success')
            TriggerServerEvent('qb-fuel:server:RentTruck', false)
        else
            QBCore.Functions.Notify(Config.messages.not_truck, 'error')
            return
        end
    end
end)

RegisterNetEvent('qb-fuel:client:ExtractOil')
AddEventHandler('qb-fuel:client:ExtractOil', function()
    local Player = QBCore.Functions.GetPlayerData()

    local veh = GetVehiclePedIsIn(PlayerPedId(), false)

    -- Check if the vehicle the ped is in is the same model from the Config.startMissionNPC.vehicle
    if GetEntityModel(veh) == GetHashKey(Config.startMissionNPC.vehicle) then
        Citizen.CreateThread(function()
            while true do
                Citizen.Wait(1)
                local coords = GetEntityCoords(PlayerPedId())
                local distance = #(coords - Config.extractOil.coords)
                if distance < 10.0 then
                    Citizen.Wait(Config.extractOil.timeToFillEachUnit * 1000 - 1)
                    TriggerServerEvent('qb-fuel:server:GiveExtractionReward')
                    QBCore.Functions.Notify(Config.messages.oilExtracted , 'success')
                else
                    QBCore.Functions.Notify(Config.messages.tooFarFromExtraction, 'error')
                    return
                end
            end
        end)
    else
        QBCore.Functions.Notify(Config.messages.not_in_vehicle, 'error')
        return
    end
end)

RegisterNetEvent('qb-fuel:client:RefineOil')
AddEventHandler('qb-fuel:client:RefineOil', function()
    local Player = QBCore.Functions.GetPlayerData()

    local veh = GetVehiclePedIsIn(PlayerPedId(), false)

    -- Check if the vehicle the ped is in is the same model from the Config.startMissionNPC.vehicle
    if GetEntityModel(veh) == GetHashKey(Config.startMissionNPC.vehicle) then
        Citizen.CreateThread(function()
            while true do
                Citizen.Wait(1)
                local coords = GetEntityCoords(PlayerPedId())
                local distance = #(coords - Config.refineOil.coords)
                if distance < 10.0 then
                    if QBCore.Functions.HasItem(Config.extractOil.item) then
                        Citizen.Wait(Config.refineOil.timeToRefineEachUnit * 1000 - 1)
                        TriggerServerEvent('qb-fuel:server:GiveRefineReward')
                        QBCore.Functions.Notify(Config.messages.oilRefined, 'success')
                    else
                        QBCore.Functions.Notify(Config.messages.not_enough_oil, 'error')
                        return
                    end
                else
                    QBCore.Functions.Notify(Config.messages.tooFarFromRefinery , 'error')
                    return
                end
            end
        end)
    else
        QBCore.Functions.Notify(Config.messages.not_in_vehicle, 'error')
        return
    end
end)

RegisterNetEvent('qb-fuel:client:openRequestsMenu')
AddEventHandler('qb-fuel:client:openRequestsMenu', function(units)
    local Player = QBCore.Functions.GetPlayerData()
    local sourceCitizenId = Player.citizenid

    -- Use the callback qb-fuel:server:getFuelRequestsForJob to get all the fuel requests
    QBCore.Functions.TriggerCallback('qb-fuel:server:getFuelRequests', function(fuelRequests)
        local elements = {
            {
                header = 'Fuel Requests',
                icon = 'fas fa-display',
                isMenuHeader = true, -- Set to true to make a nonclickable title
            }
        }
        for k, v in pairs(fuelRequests) do
            table.insert(elements, {
                header = 'Station '..v.station_id,
                txt = 'Liters: '..v.liters..' | $'..v.budget,
                icon = 'fas fa-memo',
                params = {
                    event = 'qb-fuel:client:startDelivery',
                    args = {
                        requestId = v.id,
                        liters = v.liters,
                        budget = v.budget,
                        station = v.station_id
                    }
                }
            })
        end

        if (#elements == 1) then
            table.insert(elements, {
                header = 'There are no fuel requests available',
                txt = 'Come back later!',
                icon = 'fas fa-memo',
                disabled = true,
                hidden = false,
            })
        end

        exports['qb-menu']:openMenu(elements)
    end)
end)

RegisterNetEvent('qb-fuel:client:startDelivery')
AddEventHandler('qb-fuel:client:startDelivery', function(data)
    if hasEnoughItems(data.liters) then
        TriggerServerEvent('qb-fuel:server:AcceptFuelRequest', data.requestId, data.liters, data.budget, data.station)
    else
        QBCore.Functions.Notify(Config.messages.not_enough_fuel, 'error')
    end
end)

RegisterNetEvent('qb-fuel:client:deliverFuel')
AddEventHandler('qb-fuel:client:deliverFuel', function(reqId, liters, budget, coords)
    QBCore.Functions.Notify(Config.messages.delivery_started, 'success')

    local model = 'prop_roofpipe_02'

    startPropListener(coords, reqId)
    startTimer(reqId)
end)



