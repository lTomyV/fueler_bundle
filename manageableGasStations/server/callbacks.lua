local QBCore = exports['qb-core']:GetCoreObject()

-- Create a qbCore callback to get the closest station to the player
QBCore.Functions.CreateCallback('qb-fuel:server:GetClosestStation', function(source, cb)
    local PlayerCoords = GetEntityCoords(GetPlayerPed(source))
    local ClosestStation = nil
    local ClosestDistance = nil

    for k, v in pairs(Config.stations) do
        local Distance = #(PlayerCoords - v.terminalCoords)
        if ClosestDistance ~= nil then
            if Distance < ClosestDistance then
                ClosestDistance = Distance
                ClosestStation = k
            end
        else
            ClosestDistance = Distance
            ClosestStation = k
        end
    end

    cb(ClosestStation, ClosestDistance)
end)

QBCore.Functions.CreateCallback('qb-fuel:server:GetPriceAndFuel', function(source, cb, station)
    MySQL.Async.fetchAll('SELECT * FROM fueling_stations WHERE id = @id', {
        ['@id'] = station
    }, function(result)
        if result[1] ~= nil then
            cb(result[1].pump_price, result[1].stored_gas)
        else
            cb("error")
        end
    end)
end)

QBCore.Functions.CreateCallback('qb-fuel:server:GetStationFuel', function(source, cb, station)
    MySQL.Async.fetchAll('SELECT * FROM fueling_stations WHERE id = @id', {
        ['@id'] = station
    }, function(result)
        if result[1] ~= nil then
            cb(result[1].stored_gas)
        else
            cb("error")
        end
    end)
end)

QBCore.Functions.CreateCallback('qb-fuel:server:GetStationPrice', function(source, cb, station)
    MySQL.Async.fetchAll('SELECT * FROM fueling_stations WHERE id = @id', {
        ['@id'] = station
    }, function(result)
        if result[1] ~= nil then
            cb(result[1].pump_price)
        else
            cb("error")
        end
    end)
end)

QBCore.Functions.CreateCallback('qb-fuel:server:GetStationData', function(source, cb)
    local Player = QBCore.Functions.GetPlayer(source)
    local sourceCitizenId = Player.PlayerData.citizenid

    MySQL.Async.fetchAll('SELECT * FROM fueling_stations WHERE owner = @owner', {
        ['@owner'] = sourceCitizenId
    }, function(result)
        if result[1] ~= nil then
            cb(result[1].tanks_tier, result[1].pump_price, result[1].stored_gas, result[1].balance)
        else
            cb("error")
        end
    end)
end)


-- Create a callback that recieves an id and checks if there is a station with that id
QBCore.Functions.CreateCallback('qb-fuel:server:CheckStationId', function(source, cb, station)
    local Player = QBCore.Functions.GetPlayer(source)
    local sourceCitizenId = Player.PlayerData.citizenid

    MySQL.Async.fetchAll('SELECT * FROM fueling_stations WHERE station_id = @id', {
        ['@id'] = station
    }, function(result)
        if result[1] ~= nil then
            cb(true)
        else
            cb(false)
        end
    end)
end)

-- Create a callback that buys the station
QBCore.Functions.CreateCallback('qb-fuel:server:BuyStation', function(source, cb, station)
    local Player = QBCore.Functions.GetPlayer(source)
    local sourceCitizenId = Player.PlayerData.citizenid
    
    if Player.PlayerData.money.bank >= Config.stations[station].cost then
        Player.Functions.RemoveMoney('bank', Config.stations[station].cost)
        MySQL.Async.execute('INSERT INTO fueling_stations (station_id, owner) VALUES (@station_id, @owner)', {
            ['@station_id'] = Config.stations[station].id,
            ['@owner'] = sourceCitizenId,
        })
        cb(true)
    else
        cb(false)
    end
    
end)

QBCore.Functions.CreateCallback('qb-fuel:server:CheckStationOwner', function(source, cb, station)
    local Player = QBCore.Functions.GetPlayer(source)
    local sourceCitizenId = Player.PlayerData.citizenid

    MySQL.Async.fetchAll('SELECT * FROM fueling_stations WHERE station_id = @id AND owner = @owner', {
        ['@id'] = station,
        ['@owner'] = sourceCitizenId,
    }, function(result)
        if result[1] ~= nil then
            cb(true)
        else
            cb(false)
        end
    end)
end)

QBCore.Functions.CreateCallback('qb-fuel:server:getStationFuelRequests', function(source, cb, station)
    MySQL.Async.fetchAll('SELECT * FROM fueling_requests WHERE station_id = @id', {
        ['@id'] = station
    }, function(result)
        if result[1] ~= nil then
            local fuelRequests = {}
            for k, v in pairs(result) do
                table.insert(fuelRequests, {
                    id = v.id,
                    status = v.status,
                    liters = v.liters,
                    budget = v.budget,
                })
            end
            cb(fuelRequests)
        else
            cb({})
        end
    end)
end)

RegisterServerEvent('qb-fuel:server:getStationDeliveryCoords')
AddEventHandler('qb-fuel:server:getStationDeliveryCoords', function(playerId, id, liters, budget, station)

    for k, v in pairs(Config.stations) do
        if v.id == station then
            TriggerClientEvent('qb-fuel:client:deliverFuel', playerId, id, liters, budget, v.deliverFuelCoords)
        end
    end
end)

-- Create a callback that gets all the fuel requests that its status = 0
QBCore.Functions.CreateCallback('qb-fuel:server:getFuelRequestsForJob', function(source, cb)
    MySQL.Async.fetchAll('SELECT * FROM fueling_requests WHERE status = @status', {
        ['@status'] = 0
    }, function(result)
        if result[1] ~= nil then
            local fuelRequests = {}
            for k, v in pairs(result) do
                table.insert(fuelRequests, {
                    id = v.id,
                    station = v.station_id,
                    liters = v.liters,
                    budget = v.budget,
                })
            end
            cb(fuelRequests)
        else
            cb({})
        end
    end)
end)