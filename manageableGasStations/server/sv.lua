local QBCore = exports['qb-core']:GetCoreObject()

-- Create the server event qb-fuel:server:changePumpPrice to change the pump price, this will be called from the client and will get the fuel station by its owner citizen id
RegisterServerEvent('qb-fuel:server:changePumpPrice')
AddEventHandler('qb-fuel:server:changePumpPrice', function(price)
    local Player = QBCore.Functions.GetPlayer(source)
    local sourceCitizenId = Player.PlayerData.citizenid

    MySQL.Async.execute('UPDATE fueling_stations SET pump_price = @price WHERE owner = @owner', {
        ['@price'] = price,
        ['@owner'] = sourceCitizenId
    })
end)

-- Create the server event 'qb-fuel:server:upgradeTanks' to change the tank tier, this will be called from the client and will get the fuel station by its owner citizen id
RegisterServerEvent('qb-fuel:server:upgradeTanks')
AddEventHandler('qb-fuel:server:upgradeTanks', function()
    local Player = QBCore.Functions.GetPlayer(source)
    local sourceCitizenId = Player.PlayerData.citizenid
    local _source = source
    print("GETS HERE 1")
    MySQL.Async.fetchAll('SELECT * FROM fueling_stations WHERE owner = @owner', {
        ['@owner'] = sourceCitizenId
    }, function(result)
        if result[1] ~= nil then
            if result[1].tanks_tier < 6 then
                -- Check if the player has enough money to upgrade the tanks
                local cost = Config.tanks_tiers[result[1].tanks_tier + 1].price
                local playerMoney = Player.PlayerData.money.bank
                if playerMoney >= cost then
                    Player.Functions.RemoveMoney('bank', cost)
                    -- Send a notification
                    
                    MySQL.Async.execute('UPDATE fueling_stations SET tanks_tier = @tier WHERE owner = @owner', {
                        ['@tier'] = result[1].tanks_tier + 1,
                        ['@owner'] = sourceCitizenId
                    })
                else
                    TriggerClientEvent('QBCore:Notify', _source, "You don't have enough money to upgrade your tanks", "error")
                    return
                end
            end
        end
    end)
end)

RegisterServerEvent('qb-fuel:server:cancelRequest')
AddEventHandler('qb-fuel:server:cancelRequest', function(requestId)
    local Player = QBCore.Functions.GetPlayer(source)
    local sourceCitizenId = Player.PlayerData.citizenid

    local _source = source

    MySQL.Async.fetchAll('SELECT * FROM fueling_requests WHERE id = @id', {
        ['@id'] = requestId
    }, function(result)
        if result[1] ~= nil and result[1].status ~= 1 then
            local budget = result[1].budget
            if result[1].status == 0 then
                Player.Functions.AddMoney('bank', budget)
                TriggerClientEvent('QBCore:Notify', _source, "You got your money refounded", "success")
            end
            MySQL.Async.execute('DELETE FROM fueling_requests WHERE id = @id', {
                ['@id'] = requestId
            })
        end
        
    end)
end)

RegisterServerEvent('qb-fuel:server:requestFuel')
AddEventHandler('qb-fuel:server:requestFuel', function(budget, liters)
    local Player = QBCore.Functions.GetPlayer(source)
    local sourceCitizenId = Player.PlayerData.citizenid

    local _source = source

    MySQL.Async.fetchAll('SELECT * FROM fueling_stations WHERE owner = @owner', {
        ['@owner'] = sourceCitizenId
    }, function(result)
        if result[1] ~= nil then
            local stationId = result[1].station_id
            local stationTanksTier = result[1].tanks_tier
            local stationStoredGas = result[1].stored_gas

            local playerMoney = Player.PlayerData.money.bank

            if tonumber(playerMoney) >= tonumber(budget) then
                if stationStoredGas + liters <= Config.tanks_tiers[stationTanksTier].capacity then
                    Player.Functions.RemoveMoney('bank', budget)

                    MySQL.Async.execute('INSERT INTO fueling_requests (requested_by, station_id, liters, budget) VALUES (@citizen_id, @station_id, @liters, @budget)', {
                        ['@citizen_id'] = sourceCitizenId,
                        ['@station_id'] = stationId,
                        ['@liters'] = liters,
                        ['@budget'] = budget
                    }, function(affectedRows)
                        if affectedRows > 0 then
                            MySQL.Async.fetchAll('SELECT * FROM fueling_requests WHERE station_id = @station_id', {
                                ['@station_id'] = stationId
                            }, function(result)
                                if result[1] ~= nil then
                                    local fuelRequests = {}
                                    for i = 1, #result do
                                        table.insert(fuelRequests, {
                                            id = result[i].id,
                                            requestedBy = result[i].requested_by,
                                            liters = result[i].liters,
                                            budget = result[i].budget,
                                            status = result[i].status
                                        })
                                    end
                                    TriggerClientEvent('qb-fuel:client:refreshFuelRequests', _source, fuelRequests, budget, liters)
                                end
                            end)
                        end
                    end)
                else
                    TriggerClientEvent('QBCore:Notify', _source, "Cant place the request becuse you cant store that amount of liters", "error")
                end
            else
                TriggerClientEvent('QBCore:Notify', _source, "You dont have that ammount of money to offer", "error")
            end
        end
    end)
end)

RegisterServerEvent('qb-fuel:server:pay')
AddEventHandler('qb-fuel:server:pay', function(amount, stationIndex, litersUsed)
    local stationId = Config.stations[stationIndex].id

    -- Get the station owner and print it
    MySQL.Async.fetchAll('SELECT * FROM fueling_stations WHERE station_id = @id', {
        ['@id'] = stationId
    }, function(result)
        if result[1] ~= nil then
            local stationOwner = result[1].owner
            local stationTanksTier = result[1].tanks_tier
            local stationStoredGas = result[1].stored_gas

            MySQL.Async.execute('UPDATE fueling_stations SET stored_gas = @stored_gas, balance = @balance WHERE station_id = @station_id', {
                ['@stored_gas'] = stationStoredGas - litersUsed,
                ['@station_id'] = stationId,
                ['@balance'] = result[1].balance + amount
            })
        end
    end)
end)

RegisterServerEvent('qb-fuel:server:withdrawBalance')
AddEventHandler('qb-fuel:server:withdrawBalance', function()
    local Player = QBCore.Functions.GetPlayer(source)
    local sourceCitizenId = Player.PlayerData.citizenid

    MySQL.Async.fetchAll('SELECT * FROM fueling_stations WHERE owner = @owner', {
        ['@owner'] = sourceCitizenId
    }, function(result)
        if result[1] ~= nil then
            local stationId = result[1].station_id
            local stationBalance = result[1].balance

            Player.Functions.AddMoney('bank', stationBalance)
            MySQL.Async.execute('UPDATE fueling_stations SET balance = @balance WHERE station_id = @station_id', {
                ['@balance'] = 0,
                ['@station_id'] = stationId
            })
        end
    end)
end)