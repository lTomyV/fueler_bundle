local QBCore = exports['qb-core']:GetCoreObject()

RegisterServerEvent('qb-fuel:server:RentTruck')
AddEventHandler('qb-fuel:server:RentTruck', function(bool)
    local Player = QBCore.Functions.GetPlayer(source)
    local truckPrice = Config.startMissionNPC.rentTruckCost

    if bool then
        Player.Functions.RemoveMoney('cash', truckPrice)
        TriggerClientEvent('qb-fuel:client:RentTruck', source)
    else
        Player.Functions.AddMoney('cash', truckPrice * Config.startMissionNPC.percentWhenReturn / 100)
    end    
end)

RegisterServerEvent('qb-fuel:server:GiveExtractionReward')
AddEventHandler('qb-fuel:server:GiveExtractionReward', function()
    local Player = QBCore.Functions.GetPlayer(source)
    
    Player.Functions.AddItem(Config.extractOil.item, 1)
end)

RegisterServerEvent('qb-fuel:server:GiveRefineReward')
AddEventHandler('qb-fuel:server:GiveRefineReward', function()
    local Player = QBCore.Functions.GetPlayer(source)
    
    Player.Functions.RemoveItem(Config.extractOil.item, 1)
    Player.Functions.AddItem(Config.refineOil.item, 1)
end)

QBCore.Functions.CreateCallback('qb-fuel:server:getFuelRequests', function(source, cb)
    local fuelRequests = {}
    MySQL.Async.fetchAll('SELECT * FROM fueling_requests WHERE status = @status', {
        ['@status'] = 0,
    }, function(result)
        if result[1] ~= nil then
            for k, v in pairs(result) do
                table.insert(fuelRequests, {
                    id = v.id,
                    citizenid = v.requested_by,
                    liters = v.liters,
                    budget = v.budget,
                    station_id = v.station_id,
                })
            end
        end
        cb(fuelRequests)
    end)
end)

QBCore.Functions.CreateCallback('qb-fuel:server:hasEnoughItems', function(source, cb, liters)
    local Player = QBCore.Functions.GetPlayer(source)
    local hasEnoughItems = nil


    if Player.Functions.GetItemByName(Config.refineOil.item).amount >= liters then
        hasEnoughItems = true
        Player.Functions.RemoveItem(Config.refineOil.item, liters)
    else
        hasEnoughItems = false
    end

    

    while hasEnoughItems == nil do
        Citizen.Wait(100)
    end

    cb(hasEnoughItems)
end)

RegisterServerEvent('qb-fuel:server:AcceptFuelRequest')
AddEventHandler('qb-fuel:server:AcceptFuelRequest', function(id, liters, budget, station)
    local _source = source

    -- Select the fuel request with id = id and set its status to 1 using MySQL.Async.execute
    MySQL.Async.execute('UPDATE fueling_requests SET status = @status WHERE id = @id', {
        ['@status'] = 1,
        ['@id'] = id,
    })

    local stationN = tonumber(station)

    TriggerEvent('qb-fuel:server:getStationDeliveryCoords', _source, id, liters, budget, station)
end)

RegisterServerEvent('qb-fuel:server:MissionTimeUp')
AddEventHandler('qb-fuel:server:MissionTimeUp', function(id)
    MySQL.Async.execute('UPDATE fueling_requests SET status = @status WHERE id = @id', {
        ['@status'] = 0,
        ['@id'] = id,
    })
end)

RegisterServerEvent('qb-fuel:server:unloadTruck')
AddEventHandler('qb-fuel:server:unloadTruck', function(requestId)
    local Player = QBCore.Functions.GetPlayer(source)

    -- Get the request data from the database
    MySQL.Async.fetchAll('SELECT * FROM fueling_requests WHERE id = @id', {
        ['@id'] = requestId,
    }, function(result)
        if result[1] ~= nil then
            local liters = result[1].liters
            local budget = result[1].budget

            -- Update the request to status = 2
            MySQL.Async.execute('UPDATE fueling_requests SET status = @status WHERE id = @id', {
                ['@status'] = 2,
                ['@id'] = requestId,
            })
            Player.Functions.AddMoney('bank', budget)

            -- Add the liters to the station
            MySQL.Async.execute('UPDATE fueling_stations SET stored_gas = stored_gas + @liters WHERE station_id = @station_id', {
                ['@liters'] = liters,
                ['@station_id'] = result[1].station_id,
            })
        end
    end)
end)