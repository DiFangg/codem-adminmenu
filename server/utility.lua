--[[ Never shipped with this copy. Shared helpers used by server/server.lua. ]]

local QBCore = exports['qb-core']:GetCoreObject()

function GetAdminName(source)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return 'Unknown' end
    return Player.PlayerData.charinfo.firstname .. ' ' .. Player.PlayerData.charinfo.lastname
end

---Builds the online-player summary the menu's player list / online-overview counts need.
---@return table<string, table>
function BuildOnlinePlayersData()
    local data = {}
    for _, playerId in ipairs(QBCore.Functions.GetPlayers()) do
        local Player = QBCore.Functions.GetPlayer(playerId)
        if Player then
            data[Player.PlayerData.citizenid] = {
                source = playerId,
                identifier = Player.PlayerData.citizenid,
                name = Player.PlayerData.charinfo.firstname .. ' ' .. Player.PlayerData.charinfo.lastname,
                job = Player.PlayerData.job,
                permissiondata = GetAdminPermissions(playerId),
            }
        end
    end
    return data
end

---Detailed info for the "Player Info" panel (general/inventory/vehicles/warns tabs).
---@param target number player source
function BuildPlayerInfo(target)
    local Player = QBCore.Functions.GetPlayer(target)
    if not Player then return nil end

    local playerVehicles = exports.qbx_vehicles:GetPlayerVehicles({ citizenid = Player.PlayerData.citizenid })

    return {
        identifier = Player.PlayerData.citizenid,
        name = Player.PlayerData.charinfo.firstname .. ' ' .. Player.PlayerData.charinfo.lastname,
        job = Player.PlayerData.job,
        money = Player.PlayerData.money,
        metadata = Player.PlayerData.metadata,
        playerVehicles = playerVehicles,
        inventory = exports.ox_inventory:GetInventoryItems(target),
    }
end
