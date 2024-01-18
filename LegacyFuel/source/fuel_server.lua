local QBCore = exports['qb-core']:GetCoreObject()

RegisterNetEvent('fuel:payToOwner', function(cost, stationIndex, literPrice)
	local Player = QBCore.Functions.GetPlayer(source)
	local cost = math.floor(cost + 0.5)

	if not Player or cost <= 0 then return end

	-- Based on the price of the fuel, calculate how many liters the player bought
	local liters = math.floor(cost / literPrice)

	Player.Functions.RemoveMoney('cash', cost)
	TriggerEvent('qb-fuel:server:pay', cost, stationIndex, liters)
end)

RegisterNetEvent('fuel:pay', function(cost)
	local Player = QBCore.Functions.GetPlayer(source)
	local cost = math.floor(cost + 0.5)

	if not Player or price <= 0 then return end

	Player.Functions.RemoveMoney('cash', cost)
end)

RegisterNetEvent('fuel:addPetrolCan', function()
	local Player = QBCore.Functions.GetPlayer(source)

	if not Player then return end

	Player.Functions.AddItem('weapon_petrolcan', 1)
end)
