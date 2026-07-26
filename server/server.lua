--[[
    Never shipped with this copy. Core event/callback registrations. Every handler here
    re-checks permission server-side via HasAdminPermission (editable/permissionfunction.lua)
    - the NUI/client never gets to just assert "I'm allowed to do this".

    Weather/time integrate with the real Renewed-Weathersync resource already running on
    this server (GlobalState.weather / GlobalState.currentTime - shape confirmed by reading
    Renewed-Weathersync/classes/weather.lua and server/time.lua) rather than inventing a
    separate weather system.

    Bans write to qbx_core's own `bans` table (same schema qbx_core/server/storage/players.lua
    already uses for IsPlayerBanned at connection time), so a ban issued here actually blocks
    reconnecting - not a separate, disconnected ban list.
]]

local QBCore = exports['qb-core']:GetCoreObject()

-- ═══════════════════════════════════════════════════ Online player data / menu open gate ═══

local onlinePlayersCache = {}

QBCore.Functions.CreateCallback('codem-admin:server:getPlayerData', function(source, cb)
    local perms = GetAdminPermissions(source)
    if not next(perms) then cb(false) return end

    if Config.AdminDuty then
        local Player = QBCore.Functions.GetPlayer(source)
        if not (Player and Player.PlayerData.metadata.isadminonduty) then
            cb(false)
            return
        end
    end

    cb({ permissions = perms, identifier = QBCore.Functions.GetPlayer(source).PlayerData.citizenid })
end)

QBCore.Functions.CreateCallback('codem-admin:serverIsAdmin', function(source, cb, permission)
    cb(HasAdminPermission(source, permission))
end)

---Returns the source IDs of every currently-online player holding at least one admin
---permission, so roster broadcasts never reach non-admin clients.
local function getAdminSources()
    local sources = {}
    for _, playerId in ipairs(QBCore.Functions.GetPlayers()) do
        if next(GetAdminPermissions(playerId)) then
            sources[#sources + 1] = playerId
        end
    end
    return sources
end

RegisterNetEvent('codem-adminmenu:server:loadData', function()
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end

    -- Keep the roster cache fresh for everyone regardless of who's admin, but this event
    -- fires automatically for EVERY player on load (see client/utility.lua) - the full
    -- payload (which includes other players' citizenid + granted permissions) must only
    -- ever go back to callers who are themselves admins.
    onlinePlayersCache = BuildOnlinePlayersData()
    if not next(GetAdminPermissions(src)) then return end

    TriggerClientEvent('codem-adminmenu:client:loadData', src, onlinePlayersCache)
    for _, adminSrc in ipairs(getAdminSources()) do
        TriggerClientEvent('codem-adminmenu:client:updateOnlinePlayersData', adminSrc, Player.PlayerData.citizenid, onlinePlayersCache[Player.PlayerData.citizenid])
    end
end)

-- Trusts the server's own Player.PlayerData.job over whatever job name the client sent -
-- the event still needs to accept an argument since the client always sends one.
RegisterNetEvent('codem-adminmenu:changePlayerJob', function(_)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end
    if onlinePlayersCache[Player.PlayerData.citizenid] then
        onlinePlayersCache[Player.PlayerData.citizenid].job = Player.PlayerData.job
    end
    for _, adminSrc in ipairs(getAdminSources()) do
        TriggerClientEvent('codem-adminmenu:client:updateOnlinePlayersData', adminSrc, Player.PlayerData.citizenid, onlinePlayersCache[Player.PlayerData.citizenid])
    end
end)

AddEventHandler('playerDropped', function()
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if Player then onlinePlayersCache[Player.PlayerData.citizenid] = nil end
end)

QBCore.Functions.CreateCallback('codem-admin:server:getPlayerInfo', function(source, cb, target)
    if not HasAdminPermission(source, 'playerinfo') then cb(nil) return end
    cb(BuildPlayerInfo(tonumber(target)))
end)

-- ═══════════════════════════════════════════════════ Self ("admin option") actions ═══

RegisterNetEvent('codem-admin:server:adminOptionRequest', function(data)
    local src = source
    if not data or not data.name then return end
    local admin = QBCore.Functions.GetPlayer(src)
    if not admin then return end

    if data.name == 'weather' then
        if not HasAdminPermission(src, 'weather') then return end
        local weatherType = tostring(data.value or 'CLEAR'):upper()
        GlobalState.weather = { weather = weatherType, time = 999999, windSpeed = 0.0, windDirection = 0.0, isRain = (weatherType == 'RAIN' or weatherType == 'THUNDER') }
        return
    end

    if data.name == 'servertime' then
        if not HasAdminPermission(src, 'servertime') then return end
        if type(data.value) == 'table' and data.value.hour then
            GlobalState.currentTime = { hour = math.max(0, math.min(23, tonumber(data.value.hour) or 0)), minute = math.max(0, math.min(59, tonumber(data.value.minute) or 0)) }
        end
        return
    end

    if data.name == 'allkick' then
        if not HasAdminPermission(src, 'allkick') then return end
        for _, playerId in ipairs(QBCore.Functions.GetPlayers()) do
            if tostring(playerId) ~= tostring(src) then
                DropPlayer(playerId, Config.Ban_Message or 'Kicked by admin')
            end
        end
        DiscordLog('Kick All', GetAdminName(src))
        return
    end

    local route = SelfActionRoutes[data.name]
    if not route then return end
    if not HasAdminPermission(src, route.perm) then return end

    if route.needsCoords then
        local ped = GetPlayerPed(src)
        TriggerClientEvent(route.event, src, GetEntityCoords(ped))
    elseif route.takesArg then
        TriggerClientEvent(route.event, src, data.value)
    else
        TriggerClientEvent(route.event, src)
    end

    DiscordLog(data.name, GetAdminName(src), nil, { value = data.value })
end)

-- ═══════════════════════════════════════════════════ Player-targeted actions ═══

local PlayerActionPerms = {
    kill = 'kill', revive = 'revive', freeze = 'freeze', spectate = 'spectate',
    goto_ = 'goto', bring = 'bring', openinventory = 'openinventory', clearinventory = 'clearinventory',
    changejob = 'changejob', giveitem = 'giveitem', addmoney = 'addmoney', takescreenshot = 'takescreenshot',
    sendpm = 'sendpm', giveclothingmenu = 'giveclothingmenu', kick = 'kick', ban = 'ban',
}

RegisterNetEvent('codem-adminmenu:server:adminPlayerOption', function(data)
    local src = source
    if not data or not data.name or not data.target then return end

    local permName = PlayerActionPerms[data.name] or (data.name == 'goto' and 'goto') or data.name
    if not HasAdminPermission(src, permName) then return end

    local admin = QBCore.Functions.GetPlayer(src)
    local target = QBCore.Functions.GetPlayer(tonumber(data.target))
    if not admin or not target then return end
    local targetSrc = target.PlayerData.source

    -- kill/revive/freeze/goto/bring have no client-side handler anywhere in this copy
    -- (verified across every readable client file) - done directly server-side with
    -- natives instead of inventing new client events, since FXServer already has
    -- authority to manipulate a remote player's ped/coords directly.
    if data.name == 'kill' then
        SetEntityHealth(GetPlayerPed(targetSrc), 0)
    elseif data.name == 'revive' then
        local targetPed = GetPlayerPed(targetSrc)
        SetEntityHealth(targetPed, GetEntityMaxHealth(targetPed))
        TriggerClientEvent('codem-adminmenu:notfication', targetSrc, 'You have been revived by an admin', 'notification')
    elseif data.name == 'freeze' then
        FreezeEntityPosition(GetPlayerPed(targetSrc), data.value ~= false)
    elseif data.name == 'spectate' then
        TriggerClientEvent('codem-adminmenu:spectate', src, targetSrc)
    elseif data.name == 'goto' then
        local targetCoords = GetEntityCoords(GetPlayerPed(targetSrc))
        SetEntityCoords(GetPlayerPed(src), targetCoords.x, targetCoords.y, targetCoords.z)
    elseif data.name == 'bring' then
        local adminCoords = GetEntityCoords(GetPlayerPed(src))
        SetEntityCoords(GetPlayerPed(targetSrc), adminCoords.x, adminCoords.y, adminCoords.z)
    elseif data.name == 'openinventory' then
        TriggerClientEvent('codem-adminmenu:openPlayerInventory', src, targetSrc)
    elseif data.name == 'clearinventory' then
        exports.ox_inventory:ClearInventory(targetSrc)
    elseif data.name == 'changejob' then
        if data.value and data.value.job then
            exports.qbx_core:AddPlayerToJob(target.PlayerData.citizenid, data.value.job, tonumber(data.value.grade) or 0)
        end
    elseif data.name == 'giveitem' then
        if data.value and data.value.item then
            exports.ox_inventory:AddItem(targetSrc, data.value.item, tonumber(data.value.amount) or 1)
        end
    elseif data.name == 'addmoney' then
        if data.value and data.value.amount then
            target.Functions.AddMoney(data.value.account or 'cash', tonumber(data.value.amount) or 0, 'codem-adminmenu:addmoney')
        end
    elseif data.name == 'takescreenshot' then
        TriggerClientEvent('codem-adminmenu:takePicture', targetSrc, data.value)
    elseif data.name == 'sendpm' then
        if data.value then
            TriggerClientEvent('codem-adminmenu:notfication', targetSrc, ('[PM from %s]: %s'):format(GetAdminName(src), data.value), 'notification')
        end
    elseif data.name == 'giveclothingmenu' then
        TriggerClientEvent('codem-adminmenu:openClothingMenu', targetSrc)
    elseif data.name == 'kick' then
        DropPlayer(targetSrc, data.value or Config.Ban_Message or 'Kicked by admin')
    elseif data.name == 'ban' then
        local hours = tonumber(data.value and data.value.hours)
        local expire = data.value and data.value.type == 'perma' and (os.time() + (100 * 365 * 86400)) or (os.time() + ((hours or 24) * 3600))
        local license = GetPlayerIdentifierByType(tostring(targetSrc), 'license2') or GetPlayerIdentifierByType(tostring(targetSrc), 'license')
        MySQL.insert('INSERT INTO bans (name, license, discord, ip, reason, expire, bannedby) VALUES (?, ?, ?, ?, ?, ?, ?)',
            { target.PlayerData.charinfo.firstname .. ' ' .. target.PlayerData.charinfo.lastname, license,
              GetPlayerIdentifierByType(tostring(targetSrc), 'discord'), GetPlayerIdentifierByType(tostring(targetSrc), 'ip'),
              (data.value and data.value.reason) or 'No reason specified', expire, GetAdminName(src) })
        DropPlayer(targetSrc, Config.Ban_Message or 'You have been banned')
    end

    DiscordLog(data.name, GetAdminName(src), target.PlayerData.charinfo.firstname .. ' ' .. target.PlayerData.charinfo.lastname, { value = data.value })
end)

-- ═══════════════════════════════════════════════════ Permission grant/revoke ═══

RegisterNetEvent('codem-adminmenu:server:PermissionData', function(data)
    local src = source
    if not data or not data.identifier or not data.permission then return end
    if not IsBootstrapAdmin(src) then return end -- only true (base ACE) admins can grant/revoke - never a granted-permission-only admin

    if data.revoke then
        RevokeAdminPermission(data.identifier, data.permission)
    else
        GrantAdminPermission(src, data.identifier, data.permission)
    end

    if onlinePlayersCache[data.identifier] then
        local targetSrc = onlinePlayersCache[data.identifier].source
        local newPerms = targetSrc and GetAdminPermissions(targetSrc) or {}
        onlinePlayersCache[data.identifier].permissiondata = newPerms
        for _, adminSrc in ipairs(getAdminSources()) do
            TriggerClientEvent('codem-adminmenu:updatePlayerPermission', adminSrc, data.identifier, newPerms)
        end
    end

    DiscordLog(data.revoke and 'Revoke Permission' or 'Grant Permission', GetAdminName(src), data.identifier, { permission = data.permission })
end)

-- ═══════════════════════════════════════════════════ Bans ═══

QBCore.Functions.CreateCallback('codem-admin:server:searchBan', function(source, cb, text)
    if not HasAdminPermission(source, 'bannedplayers') then cb({}) return end
    local results = MySQL.query.await('SELECT * FROM bans WHERE name LIKE ? OR license LIKE ? ORDER BY expire DESC LIMIT 50', { '%' .. text .. '%', '%' .. text .. '%' })
    cb(results)
end)

QBCore.Functions.CreateCallback('codem-admin:server:getBannedPlayers', function(source, cb)
    if not HasAdminPermission(source, 'bannedplayers') then cb({}) return end
    local results = MySQL.query.await('SELECT * FROM bans WHERE expire > ? ORDER BY expire DESC LIMIT 200', { os.time() })
    cb(results)
end)

RegisterNetEvent('codem-adminmenu:server:offlineBanPlayer', function(data)
    local src = source
    if not HasAdminPermission(src, 'offlineban') then return end
    if not data or not data.license then return end

    local hours = tonumber(data.hours)
    local expire = data.type == 'perma' and (os.time() + (100 * 365 * 86400)) or (os.time() + ((hours or 24) * 3600))

    MySQL.insert('INSERT INTO bans (name, license, discord, ip, reason, expire, bannedby) VALUES (?, ?, ?, ?, ?, ?, ?)',
        { data.name or 'Unknown', data.license, data.discord, data.ip, data.reason or 'No reason specified', expire, GetAdminName(src) })

    DiscordLog('Offline Ban', GetAdminName(src), data.name, { reason = data.reason })
end)
