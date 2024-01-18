local QBCore = exports['qb-core']:GetCoreObject()
local canBuy = false
local ownsNearStation = false

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(1000)
        local nearestStation, stationDistance = getNearestStation()
        
        if nearestStation ~= nil and not canBuy then
            if stationDistance <= 15 then
                -- Use the callback CheckStationId
                QBCore.Functions.TriggerCallback('qb-fuel:server:CheckStationId', function(result)
                    if result == false then
                        canBuy = true
                    end
                end, Config.stations[nearestStation].id)
            end
        end
        
        if not ownsNearStation then
            if stationDistance <= 15 then
                QBCore.Functions.TriggerCallback('qb-fuel:server:CheckStationOwner', function(result)
                    ownsNearStation = result
                end, Config.stations[nearestStation].id)
            end
        end
    end
end)

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        if canBuy then
            local nearestStation, stationDistance = getNearestStation()
            if stationDistance <= 5 then
                Draw3DText(Config.stations[nearestStation].terminalCoords[1], Config.stations[nearestStation].terminalCoords[2], Config.stations[nearestStation].terminalCoords[3], "Press [~g~E~w~] to buy this gas station for ~g~$" .. Config.stations[nearestStation].cost)
                if IsControlJustPressed(0, 38) then
                    QBCore.Functions.TriggerCallback('qb-fuel:server:BuyStation', function(result)
                        if result == true then
                            QBCore.Functions.Notify("You bought this gas station for ~g~$" .. Config.stations[nearestStation].cost, "success")
                            canBuy = false
                        else
                            QBCore.Functions.Notify("You don't have enough money to buy this gas station", "error")
                            canBuy = false
                        end
                    end, nearestStation)
                end
            end
        elseif ownsNearStation then
            local nearestStation, stationDistance = getNearestStation()
            if stationDistance <= 2 then
                Draw3DText(Config.stations[nearestStation].terminalCoords[1], Config.stations[nearestStation].terminalCoords[2], Config.stations[nearestStation].terminalCoords[3], "Press [~g~E~w~] to open the manager terminal")
                if IsControlJustPressed(0, 38) then
                    TriggerEvent('qb-fuel:client:OpenStationTerminal', Config.stations[nearestStation])
                end
            end
        end
        --print("canBuy: " .. tostring(canBuy))
        --print("ownsNearStation: " .. tostring(ownsNearStation))
    end
end)

function getNearestStation()
    local PlayerCoords = GetEntityCoords(GetPlayerPed(-1))
    local ClosestStation = nil
    local ClosestDistance = nil
    for k, v in pairs(Config.stations) do
        local Distance = GetDistanceBetweenCoords(PlayerCoords, v.terminalCoords, true)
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
    return ClosestStation, ClosestDistance
end


function Draw3DText(x, y, z, text)
    local onScreen, _x, _y = World3dToScreen2d(x, y, z)
    local p = GetGameplayCamCoords()
    local distance = GetDistanceBetweenCoords(p.x, p.y, p.z, x, y, z, 1)
    local scale = (1 / distance) * 2
    local fov = (1 / GetGameplayCamFov()) * 100
    local scale = scale * fov * 0.3
    if onScreen then
        SetTextScale(0.0, scale)
        SetTextFont(0)
        SetTextProportional(1)
        SetTextColour(255, 255, 255, 215)
        SetTextDropshadow(0, 0, 0, 0, 255)
        SetTextEdge(2, 0, 0, 0, 150)
        SetTextDropShadow()
        SetTextOutline()
        SetTextEntry("STRING")
        SetTextCentre(1)
        AddTextComponentString(text)
        DrawText(_x, _y)
    end
end