--[[
    Never shipped with this copy. Handles the "Add Vehicle To Player" (Config.mainCategory
    vehicleoption.addvehicletoplayer, modal = "addvehicletoplayer") admin action - unlike
    "givevehicle" (which just spawns a temp vehicle in front of the admin, fully handled
    client-side already in editable/event.lua), this persists a vehicle into the target
    player's garage via qbx_vehicles - already used the same way by azard_giftcode/server
    in this codebase.
]]

local QBCore = exports['qb-core']:GetCoreObject()

RegisterNetEvent('codem-adminmenu:server:giveVehicleToPlayer', function(data)
    local src = source
    if not HasAdminPermission(src, 'addvehicletoplayer') then return end
    if not data or not data.model or not data.target then return end

    local target = QBCore.Functions.GetPlayer(tonumber(data.target))
    if not target then return end

    if not IsModelValid(GetHashKey(data.model)) then
        TriggerClientEvent('codem-adminmenu:notfication', src, 'Invalid vehicle model', 'notification')
        return
    end

    local ok, err = exports.qbx_vehicles:CreatePlayerVehicle({
        model = data.model,
        citizenid = target.PlayerData.citizenid,
    })

    local admin = QBCore.Functions.GetPlayer(src)
    if ok then
        TriggerClientEvent('codem-adminmenu:notfication', src, 'Vehicle added to player garage', 'notification')
        DiscordLog('Add Vehicle To Player', admin.PlayerData.charinfo.firstname .. ' ' .. admin.PlayerData.charinfo.lastname,
            target.PlayerData.charinfo.firstname .. ' ' .. target.PlayerData.charinfo.lastname, { model = data.model })
    else
        TriggerClientEvent('codem-adminmenu:notfication', src, 'Failed to add vehicle: ' .. tostring(err), 'notification')
    end
end)
