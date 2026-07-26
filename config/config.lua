Config = {}
Config.Framework = "qb" -- esx, oldesx, qb, oldqb
Config.SQL = "oxmysql"  -- oxmysql, ghmattimysql, mysql-async
Config.ItemImagesFolder = "nui://ox_inventory/web/images/"
Config.ExampleProfilePicture =
"https://cdn.discordapp.com/attachments/983471660684423240/1147567519712940044/example-pp.png"
Config.Inventory =
"ox_inventory"                                        -- qb_inventory , esx_inventory , ox_inventory , codem-inventory, qs_inventory
Config.ClothingMenu =
"illenium-appearance"                                         -- fivem-appearance -- illenium-appearance -- codem-appearance -- esx_skin - -qb-clothing

Config.RegisterKeyMapping = true                      -- true / false
Config.KeyMapping = "F11"                          -- keymapping name
Config.NotRegisterKeyMapping = 316                    -- if you want to register more than one keymapping, you can add it here -- https://docs.fivem.net/docs/game-references/controls/

Config.Ban_Message = "You are banned from the server" -- Ban message

Config.CodemVipSystem = false                         -- true / false

Config.AdminDuty = false                              -- Make it true if you want admins to comply with certain conditions before taking action

Config.FuelSystem = "cdn-fuel"                      -- LegacyFuel / x-fuel

Config.SetAdminMenuCommand = "setadmin"      -- Set Admin Menu Command

Config.SetVehicleFuel = function(vehicle, fuel_level)
    if Config.FuelSystem == "cdn-fuel" then
        return exports['cdn-fuel']:SetFuel(vehicle, fuel_level)
    elseif Config.FuelSystem == "LegacyFuel" then
        return exports["LegacyFuel"]:SetFuel(vehicle, fuel_level)
    elseif Config.FuelSystem == "x-fuel" then
        return exports["x-fuel"]:SetFuel(vehicle, fuel_level)
    else
        return SetVehicleFuelLevel(vehicle, fuel_level + 0.0)
    end
end


Config.Vehiclekey = true
Config.VehicleSystem = "qb-vehiclekeys"        -- cd_garage / qs-vehiclekeys / wasabi-carlock / qb-vehiclekeys

Config.GiveVehicleKey = function(plate, model) -- you can change vehiclekeys export if you use another vehicle key system
    if Config.Vehiclekey then
        if Config.VehicleSystem == "cd_garage" then
            TriggerEvent("cd_garage:AddKeys", exports["cd_garage"]:GetPlate(vehicle))
        elseif Config.VehicleSystem == "qs-vehiclekeys" then
            exports["qs-vehiclekeys"]:GiveKeys(plate, model)
        elseif Config.VehicleSystem == "wasabi-carlock" then
            exports.wasabi_carlock:GiveKey(plate)
        elseif Config.VehicleSystem == "qb-vehiclekeys" then
            TriggerServerEvent("qb-vehiclekeys:server:AcquireVehicleKeys", plate)
        end
    end
end

Config.AllowPermission = {
    { name = "allpermission",      icon = "allpermissionicon",      label = "Full Quyền" },
    { name = "giveperm",           icon = "givepermicon",           label = "Cấp Quyền" },
    { name = "revive",             icon = "reviveicon",             label = "Hồi Sinh" },
    { name = "invisible",          icon = "invicibleicon",          label = "Tàng Hình" },
    { name = "cleararea",          icon = "clearareaicon",          label = "Xóa Khu Vực" },
    { name = "clearvehicle",       icon = "clearvehicleicon",       label = "Xóa Xe" },
    { name = "playername",         icon = "playernameicon",         label = "Tên Người Chơi" },
    { name = "noclip",             icon = "noclipicon",             label = "Bay Tự Do (Noclip)" },
    { name = "godmode",            icon = "godmodeicon",            label = "Bất Tử (Godmode)" },
    { name = "heal",               icon = "healicon",               label = "Hồi Máu" },
    { name = "repairvehicle",      icon = "repairvehicleicon",      label = "Sửa Xe" },
    { name = "gastank",            icon = "gastankicon",            label = "Đổ Xăng" },
    { name = "announcement",       icon = "announcementicon",       label = "Thông Báo" },
    { name = "kill",               icon = "killicon",               label = "Giết" },
    { name = "freeze",             icon = "freezeicon",             label = "Đóng Băng" },
    { name = "openinventory",      icon = "openinventoryicon",      label = "Mở Kho Đồ" },
    { name = "copyvector3",        icon = "copyvectoricon",         label = "Copy Vector3" },
    { name = "copyvector4",        icon = "copyvector4icon",        label = "Copy Vector4" },
    { name = "copyxyz",            icon = "copyvector4icon",        label = "Copy XYZ" },
    { name = "armor",              icon = "armoricon",              label = "Áo Giáp" },
    { name = "copyheading",        icon = "copyheadingicon",        label = "Copy Hướng (Heading)" },
    { name = "showcoords",         icon = "showcoordsicon",         label = "Hiện Tọa Độ" },
    { name = "devlaser",           icon = "devlasericon",           label = "Laser Dev" },
    { name = "givevehicle",        icon = "givevehicleicon",        label = "Thêm Xe" },
    { name = "addvehicletoplayer", icon = "addvehicletoplayericon", label = "Thêm Xe Cho Người Chơi" },
    { name = "changejob",          icon = "changejobicon",          label = "Đổi Nghề" },
    { name = "giveitem",           icon = "giveitemicon",           label = "Thêm Vật Phẩm" },
    { name = "addmoney",           icon = "addmoneyicon",           label = "Thêm Tiền" },
    { name = "sendpm",             icon = "sendpmicon",             label = "Gửi Tin Nhắn Riêng" },
    { name = "playerinfo",         icon = "playerinfoicon",         label = "Thông Tin Người Chơi" },
    { name = "goto",               icon = "gotoicon",               label = "Đến Người Chơi" },
    { name = "bring",              icon = "bringicon",              label = "Kéo Về" },
    { name = "spectate",           icon = "spectateicon",           label = "Theo Dõi (Spectate)" },
    { name = "giveclothingmenu",   icon = "giveclothingmenuicon",   label = "Mở Menu Quần Áo" },
    { name = "takescreenshot",     icon = "takescreenshoticon",     label = "Chụp Màn Hình" },
    { name = "kick",               icon = "kickicon",               label = "Đá Người Chơi" },
    { name = "ban",                icon = "banicon",                label = "Cấm Người Chơi" },
    { name = "allkick",            icon = "kickicon",               label = "Đá Tất Cả Người Chơi" },
    { name = "adminduty",          icon = "adminoutfiticon",        label = "Chế Độ Admin" },
    { name = "weather",            icon = "weathericon",            label = "Thời Tiết" },
    { name = "servertime",         icon = "servertimeicon",         label = "Giờ Server" },
    { name = "clearinventory",     icon = "clearinventoryicon",     label = "Xóa Kho Đồ" },
    { name = "offlineban",         icon = "banicon",                label = "Cấm Offline" },
    { name = "bannedplayers",      icon = "bannedplayersicon",      label = "Danh Sách Người Bị Cấm" },
}

Config.OnlineOverviews = {
    { name = "admin",     label = "Admin",     count = 0, icon = "onlineadminicon" },
    { name = "police",    label = "Cảnh Sát",    count = 0, icon = "onlinepoliceicon" },
    { name = "ambulance", label = "Bác Sĩ", count = 0, icon = "onlineemsicon" },
    { name = "mechanic",  label = "Sửa Xe",  count = 0, icon = "onlinemechanicicon" }
}

Config.playerinfoCategory = {
    { name = "general",   label = "Tổng Quan" },
    { name = "inventory", label = "Kho Đồ" },
    { name = "vehicles",  label = "Phương Tiện" },
    { name = "warns",     label = "Cảnh Cáo" }
}

Config.NoclipDesc = {
    { keybind = "W",          label = "Forward" },
    { keybind = "S",          label = "Backward" },
    { keybind = "A",          label = "Left" },
    { keybind = "D",          label = "Right" },
    { keybind = "Q",          label = "Up" },
    { keybind = "E",          label = "Down" },
    { keybind = "LShift",     label = "Speed" },
    { keybind = "MOUSEWHEEL", label = "Adjust Speed" }
}

Config.LaserKeybind = {
    { keybind = "G", label = "Copy Coords" },
    { keybind = "H", label = "Delete" }
}

Config.WeatherOption = {
    { name = "extrasunny", label = "Nắng Gắt" },
    { name = "clear",      label = "Trời Quang" },
    { name = "neutral",    label = "Trung Tính" },
    { name = "smog",       label = "Sương Khói" },
    { name = "foggy",      label = "Sương Mù" },
    { name = "overcast",   label = "Tuyết" },
    { name = "clearing",   label = "Trời Quang" },
    { name = "rain",       label = "Mưa" },
    { name = "thunder",    label = "Sấm Sét" },
    { name = "snow",       label = "Tuyết" },
    { name = "blizzard",   label = "Bão Tuyết" },
    { name = "halloween",  label = "Halloween" }
}

Config.BanSettings = {
    { label = "Hours", type = "hours", value = 1 },
    { label = "Hours", type = "hours", value = 2 },
    { label = "Hours", type = "hours", value = 6 },
    { label = "Hours", type = "hours", value = 12 },
    { label = "Day",   type = "day",   value = 1 },
    { label = "Day",   type = "day",   value = 2 },
    { label = "Day",   type = "day",   value = 5 },
    { label = "Day",   type = "day",   value = 7 },
    { label = "Perma", type = "perma", value = "" }
}

Config.mainCategory = {
    {
        name = "adminoption",
        label = "Admin Options",
        elements = {
            { name = "searchbaradmin" },
            { name = "announcement",  label = "Thông Báo",     icon = "announcementicon",  functionname = "CodemAdminMenuAnnouncement" },
            { name = "revive",        label = "Hồi Sinh",           icon = "reviveicon",        functionname = "CodemAdminMenuAdminRevive" },
            { name = "heal",          label = "Hồi Máu",             icon = "healicon",          functionname = "CodemAdminMenuAdminHeal" },
            { name = "invisible",     label = "Tàng Hình",        icon = "invicibleicon",     functionname = "CodemAdminMenuInvisible",    checked = true },
            { name = "adminduty",     label = "Admin Duty",       icon = "adminoutfiticon",   functionname = "CodemAdminMenuAdminDuty",    checked = true },
            { name = "noclip",        label = "Bay Tự Do (NoClip)",           icon = "noclipicon",        functionname = "CodemAdminMenuNoclip",       checked = true },
            { name = "playername",    label = "Tên Người Chơi",      icon = "playernameicon",    functionname = "CodemAdminMenuPlayerName",   checked = true },
            { name = "allkick",       label = "Đá Cả Server", icon = "kickicon",          functionname = "CodemAdminMenuKickAll" },
            { name = "armor",         label = "Giáp",            icon = "armoricon",         functionname = "CodemAdminMenuArmor" },
            { name = "godmode",       label = "Bất Tử",          icon = "godmodeicon",       functionname = "CodemAdminMenuGodmode",      checked = true },
            { name = "offlineban",    label = "Offline Ban",      icon = "banicon", },
            { name = "bannedplayers", label = "Banned Players",   icon = "bannedplayersicon", functionname = "CodemAdminMenuBannedPlayers" }

        }
    },
    {
        name = "playeroption",
        label = "Player Options",
        elements = {
            { name = "searchbarplayer" }
        }
    },
    {
        name = "developeroption",
        label = "Developer Options",
        elements = {
            { name = "noclip",      label = "Noclip",       icon = "noclipicon",      functionname = "CodemAdminMenuNoclip",      checked = true },
            { name = "showcoords",  label = "Show Coords",  icon = "showcoordsicon",  functionname = "CodemAdminMenuShowCoords",  checked = true },
            { name = "copyvector3", label = "Copy Vector3", icon = "copyvectoricon",  functionname = "CodemAdminMenuCopyVector",  copy = true },
            { name = "copyvector4", label = "Copy Vector4", icon = "copyvector4icon", functionname = "CodemAdminMenuCopyVector4", copy = true },
            { name = "copyxyz",     label = "Copy XYZ",     icon = "copyvectoricon",  functionname = "CodemAdminMenuCopyXYZ",     copy = true },
            { name = "copyheading", label = "Copy Heading", icon = "copyheadingicon", functionname = "CodemAdminMenuCopyHeading", copy = true },
            { name = "devlaser",    label = "Dev Laser",    icon = "devlasericon",    functionname = "CodemAdminMenuDevLaser",    checked = true }
        }
    },
    {
        name = "serveroption",
        label = "Server Options",
        elements = {
            { name = "weather",      label = "Thời Tiết",       icon = "weathericon" },
            { name = "servertime",   label = "Thời Gian",          icon = "servertimeicon" },
            { name = "cleararea",    label = "Clear Khu Vực",    icon = "clearareaicon",    functionname = "CodemAdminMenuClearArea" },
            { name = "clearvehicle", label = "Clear Phương Tiện", icon = "clearvehicleicon", functionname = "CodemAdminMenuClearVehicle" }
        }
    },
    {
        name = "vehicleoption",
        label = "Vehicle Options",
        elements = {
            { name = "repairvehicle",      label = "Sửa",          icon = "repairvehicleicon",      functionname = "CodemAdminMenuRepairVehicle" },
            { name = "gastank",            label = "Bơm Đầy Xăng",       icon = "gastankicon",            functionname = "CodemAdminMenuGasTank" },
            { name = "givevehicle",        label = "Tạo Phương Tiện",           icon = "givevehicleicon",        functionname = "CodemAdminMenuGiveVehicle",         modal = "givevehicle",        vehicle = true },
            { name = "addvehicletoplayer", label = "Thêm xe vào database", icon = "addvehicletoplayericon", functionname = "CodemAdminMenuGiveVehicleToPlayer", modal = "addvehicletoplayer", vehicle = true }
        }
    }
}


Config.PlayerOptions = {
    { name = "playerinfo",       label = "Thông tin người chơi",        icon = "playerinfoicon" },
    { name = "kill",             label = "Giết",               icon = "killicon",             functionname = "CodemAdminMenuKill" },
    { name = "revive",           label = "Hồi Sinh",             icon = "reviveicon",           functionname = "CodemAdminMenuAdminRevive" },
    { name = "freeze",           label = "Đóng Băng",             icon = "freezeicon",           functionname = "CodemAdminMenuFreeze" },
    { name = "spectate",         label = "Theo Dõi",           icon = "spectateicon",         functionname = "CodemAdminMenuSpectate" },
    { name = "goto",             label = "Đi Tới",               icon = "gotoicon",             functionname = "CodemAdminMenuGoto" },
    { name = "bring",            label = "Mang Tới",              icon = "bringicon",            functionname = "CodemAdminMenuBring" },
    { name = "openinventory",    label = "Mở Inventory",     icon = "openinventoryicon",    functionname = "CodemAdminMenuOpenInventory" },
    { name = "clearinventory",   label = "Xóa Inventory",    icon = "clearinventoryicon",   functionname = "CodemAdminMenuClearInventory" },
    { name = "changejob",        label = "Đổi Nghề",         icon = "changejobicon",        functionname = "CodemAdminMenuChangeJob" },
    { name = "giveitem",         label = "Thêm Item",          icon = "giveitemicon",         functionname = "CodemAdminMenuGiveItem" },
    { name = "addmoney",         label = "Thêm Money",          icon = "addmoneyicon",         functionname = "CodemAdminMenuAddMoney" },
    { name = "takescreenshot",   label = "Take Screenshot",    icon = "takescreenshoticon",   functionname = "CodemAdminMenuScreenShot" },
    { name = "sendpm",           label = "Gửi Tin Nhắn",            icon = "sendpmicon",           functionname = "CodemAdminMenuSendPM" },
    { name = "giveclothingmenu", label = "Give Clothing Menu", icon = "giveclothingmenuicon", functionname = "CodemAdminMenuGiveClothingMenu" },
    { name = "kick",             label = "Đá",               icon = "kickicon",             functionname = "CodemAdminMenuKick" },
    { name = "ban",              label = "Ban",                icon = "banicon",              functionname = "CodemAdminMenuBan" },
    { name = "permission",       label = "Quyền Hạn",         icon = "permissionsicon" }
}

Config.AdminClothes = {
    { jacket = 246,  texture = 0 },
    { shirt = 15,    texture = 0 },
    { arms = 3,      texture = 0 },
    { legs = 95,     texture = 0 },
    { shoes = 68,    texture = 0 },
    { mask = 123,    texture = 0 },
    { chain = 0,     texture = 11 },
    { decals = 0,    texture = 11 },
    { helmet = 0,    texture = 11 },
    { glasses = 0,   texture = 11 },
    { watches = 0,   texture = 11 },
    { bracelets = 0, texture = 11 }
}

Config.LaserInfo = {
    ["object"] = {
        elements = {
            { name = "modelhash",     label = "Model Hash",     value = false, icon = "modelhashicon",     addborder = true },
            { name = "entityid",      label = "Entity ID",      value = false, icon = "entityidicon" },
            { name = "objectname",    label = "Object Name",    value = false, icon = "objectnameicon" },
            { name = "netid",         label = "Net ID",         value = false, icon = "netidicon" },
            { name = "entityowner",   label = "Entity Owner",   value = false, icon = "entityownericon",   addborder = true },
            { name = "currenthealth", label = "Current Health", value = false, icon = "currenthealthicon", addborder = true },
            { name = "distance",      label = "Distance",       value = false, icon = "distanceicon" },
            { name = "heading",       label = "Heading",        value = false, icon = "headingicon" },
            { name = "coords",        label = "Coords",         value = false, icon = "coordsicon" },
            { name = "rotation",      label = "Rotation",       value = false, icon = "rotationicon" },
            { name = "velocity",      label = "Velocity",       value = false, icon = "velocityicon" }
        }
    },
    ["ped"] = {
        elements = {
            { name = "modelhash",        label = "Model Hash",          value = false, icon = "modelhashicon",        addborder = true },
            { name = "entityid",         label = "Entity ID",           value = false, icon = "entityidicon" },
            { name = "objectname",       label = "Object Name",         value = false, icon = "objectnameicon" },
            { name = "netid",            label = "Net ID",              value = false, icon = "netidicon" },
            { name = "entityowner",      label = "Entity Owner",        value = false, icon = "entityownericon",      addborder = true },
            { name = "currenthealth",    label = "Current Health",      value = false, icon = "currenthealthicon" },
            { name = "maxhealth",        label = "Max Health",          value = false, icon = "maxhealthicon" },
            { name = "armour",           label = "Armour",              value = false, icon = "armouricon" },
            { name = "relationgroup",    label = "Relation Group",      value = false, icon = "relationgroupicon" },
            { name = "relationtoplayer", label = "Relation To Player ", value = false, icon = "relationtoplayericon", addborder = true },
            { name = "distance",         label = "Distance",            value = false, icon = "distanceicon" },
            { name = "heading",          label = "Heading",             value = false, icon = "headingicon" },
            { name = "coords",           label = "Coords",              value = false, icon = "coordsicon" },
            { name = "rotation",         label = "Rotation",            value = false, icon = "rotationicon" },
            { name = "velocity",         label = "Velocity",            value = false, icon = "velocityicon" }
        }
    },
    ["vehicle"] = {
        elements = {
            { name = "modelhash",    label = "Model Hash",    value = false, icon = "modelhashicon",    addborder = true },
            { name = "entityid",     label = "Entity ID",     value = false, icon = "entityidicon" },
            { name = "objectname",   label = "Object Name",   value = false, icon = "objectnameicon" },
            { name = "netid",        label = "Net ID",        value = false, icon = "netidicon" },
            { name = "entityowner",  label = "Entity Owner",  value = false, icon = "entityownericon",  addborder = true },
            { name = "rpm",          label = "RPM",           value = false, icon = "rpmicon" },
            { name = "kmh",          label = "KMH",           value = false, icon = "kmhicon" },
            { name = "gear",         label = "Current Gear",  value = false, icon = "gearicon" },
            { name = "acceleration", label = "Acceleration",  value = false, icon = "accelerationicon" },
            { name = "bodyhealth",   label = "Body Health",   value = false, icon = "bodyhealthicon" },
            { name = "enginehealth", label = "Engine Health", value = false, icon = "enginehealthicon", addborder = true },
            { name = "distance",     label = "Distance",      value = false, icon = "distanceicon" },
            { name = "heading",      label = "Heading",       value = false, icon = "headingicon" },
            { name = "coords",       label = "Coords",        value = false, icon = "coordsicon" },
            { name = "rotation",     label = "Rotation",      value = false, icon = "rotationicon" },
            { name = "velocity",     label = "Velocity",      value = false, icon = "velocityicon" }
        }
    }
}
