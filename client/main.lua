Core = nil
nuiLoaded = false
menuOpen = false



function NuiMessage(action, payload)
    while not nuiLoaded do
        Wait(0)
    end
    SendNUIMessage({
        action = action,
        payload = payload
    })
end

RegisterNUICallback("loaded", function(data, cb)
    nuiLoaded = true
    cb("ok")
end)

Citizen.CreateThread(function()
    while not nuiLoaded do
        Wait(0)
    end
    NuiMessage('ItemImagesFolder', Config.ItemImagesFolder)
    NuiMessage('CONFIG_ALLOWPERM', Config.AllowPermission)
    NuiMessage('CONFIG_LOCALES', Config.Locales)
    NuiMessage('CONFIG_ONLINEOVER', Config.OnlineOverviews)
    NuiMessage('CONFIG_PLAYERINFO', Config.playerinfoCategory)
    NuiMessage('CONFIG_PLAYEROPTIONS', Config.PlayerOptions)
    NuiMessage('CONFIG_BANSETTINGS', Config.BanSettings)
    NuiMessage('CONFIG_LASERINFO', Config.LaserInfo)
    NuiMessage('CONFIG_NOCLIP', Config.NoclipDesc)
    NuiMessage('CONFIG_WEATHER', Config.WeatherOption)
    NuiMessage('CONFIG_LASERKEYBIND', Config.LaserKeybind)
    NuiMessage('maincategory', Config.mainCategory)
end)



CreateThread(function()
    while Core == nil do
        Wait(0)
    end
    while not nuiLoaded do
        if NetworkIsSessionStarted() then
            SendNUIMessage({
                action = "CHECK_NUI",

            })
        end
        Wait(2000)
    end
end)
RegisterNUICallback('closeMenu', function(_, cb)
    SetNuiFocus(false, false)
    SetNuiFocusKeepInput(false)
    menuOpen = false
    cb('ok')
end)

RegisterNUICallback('mouseaction', function(data, cb)
    if menuOpen then
        if data then
            SetNuiFocus(true, true)
            SetNuiFocusKeepInput(false)
        else
            SetNuiFocus(true, false)
            SetNuiFocusKeepInput(true)
        end
    end
    cb('ok')
end)


onlinePlayersData = {}




Citizen.CreateThread(function()
    if Config.RegisterKeyMapping then
        RegisterKeyMapping('adminmenu', 'adminmenu', 'keyboard', Config.KeyMapping)
        RegisterCommand('adminmenu', function()
            local playerData = TriggerCallback('codem-admin:server:getPlayerData')
            if playerData then
                SetNuiFocus(true, false)
                SetNuiFocusKeepInput(true)
                menuOpen = true
                NuiMessage('openMenu', {
                    onlinePlayersData = onlinePlayersData,
                    playerData = playerData
                })
            end
        end)
    else
        Citizen.CreateThread(function()
            while true do
                Citizen.Wait(1)
                if IsControlJustPressed(0, Config.NotRegisterKeyMapping) then
                    local playerData = TriggerCallback('codem-admin:server:getPlayerData')
                    if playerData then
                        SetNuiFocus(true, false)
                        SetNuiFocusKeepInput(true)
                        menuOpen = true
                        NuiMessage('openMenu', {
                            onlinePlayersData = onlinePlayersData,
                            playerData = playerData
                        })
                    end
                end
            end
        end)
    end
end)

RegisterNetEvent('codem-adminmenu:client:loadData', function(onlineData)
    onlinePlayersData = onlineData
    NuiMessage('loadData', onlinePlayersData)
end)

RegisterNetEvent('codem-adminmenu:client:updateOnlinePlayersData', function(identifier, onlinedata)
    if onlinePlayersData[identifier] then
        onlinePlayersData[identifier] = nil
    end
    onlinePlayersData[identifier] = onlinedata
    NuiMessage('loadData', onlinePlayersData)
end)

RegisterNetEvent('codem-adminmenu:updatePlayerPermission', function(identifier, permissiondata)
    if onlinePlayersData[identifier] then
        onlinePlayersData[identifier].permissiondata = permissiondata
        local data = {
            identifier = identifier,
            permissiondata = permissiondata
        }
        NuiMessage('UPDATE_PLAYER_PERMISSION', data)
    end
end)


RegisterNUICallback('adminOptions', function(data, cb)
    if data then
        TriggerServerEvent('codem-admin:server:adminOptionRequest', data)
    end
    cb('ok')
end)

RegisterNUICallback('adminPlayerOptions', function(data, cb)
    if data then
        TriggerServerEvent('codem-adminmenu:server:adminPlayerOption', data)
    end
    cb('ok')
end)

RegisterNUICallback('adminOptionsPermission', function(data, cb)
    if data then
        TriggerServerEvent('codem-adminmenu:server:PermissionData', data)
    end
    cb('ok')
end)

RegisterNUICallback('searchBan', function(text, cb)
    local result = TriggerCallback('codem-admin:server:searchBan', text)
    cb(result)
end)

RegisterNUICallback('offlineBanData', function(data, cb)
    if data then
        TriggerServerEvent('codem-adminmenu:server:offlineBanPlayer', data)
    end
    cb('ok')
end)

RegisterNUICallback('bannedPlayers', function(data, cb)
    local result = TriggerCallback('codem-admin:server:getBannedPlayers')
    cb(result)
end)

RegisterNUICallback('playerInfo', function(data, cb)
    local playerInfoData = TriggerCallback('codem-admin:server:getPlayerInfo', data)
    if Config.Framework == 'esx' or Config.Framework == 'oldesx' then
        if playerInfoData and playerInfoData.playerVehicles then
            for key, vehicleData in pairs(playerInfoData.playerVehicles) do
                if type(vehicleData) == "table" then
                    local vehicleModel = string.lower(vehicleData.vehicle)
                    vehicleData.label = GetDisplayNameFromVehicleModel(GetHashKey(vehicleModel)) or "CARNOTFOUND"
                end
            end
        end
    else
        if playerInfoData and playerInfoData.playerVehicles then
            for key, vehicleData in pairs(playerInfoData.playerVehicles) do
                if type(vehicleData) == "table" then
                    local vehicleModel = string.lower(vehicleData.vehicle)
                    vehicleData.label = GetDisplayNameFromVehicleModel(GetHashKey(vehicleModel)) or "CARNOTFOUND"
                end
            end
        end
    end
    cb(playerInfoData)
end)

RegisterNUICallback("OnInputFocus", function(_, cb)
    SetNuiFocusKeepInput(false)
    cb('ok')
end)

RegisterNUICallback("OnInputFocusRemove", function(_, cb)
    SetNuiFocusKeepInput(true)
    cb('ok')
end)


function TriggerCallback(name, data)
    local deadline = GetGameTimer() + 10000
    while Core == nil and GetGameTimer() < deadline do Wait(50) end
    if Core == nil then return false end

    local incomingData = false
    local completed = false
    local function receive(payload)
        incomingData = payload
        completed = true
    end

    if Config.Framework == 'esx' then
        Core.TriggerServerCallback(name, receive, data)
    else
        Core.Functions.TriggerCallback(name, receive, data)
    end

    deadline = GetGameTimer() + 10000
    while not completed and GetGameTimer() < deadline do Wait(10) end
    return completed and incomingData or false
end
