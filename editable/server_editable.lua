--[[
    Never shipped with this copy. Routes "self" admin actions (things the admin does to
    their OWN character - Config.mainCategory adminoption/developeroption/serveroption/
    vehicleoption entries) to the matching client event already defined in
    editable/event.lua (client-side), after a server-side permission check. Kept editable
    and separate from server/server.lua so new self-actions can be added here without
    touching the core dispatch/permission/ban logic.

    Maps option name -> permission name -> client event to trigger back on the admin's own
    client. Options not in this table but requiring server-only work (weather, servertime,
    allkick, offlineban, bannedplayers) are handled directly in server/server.lua instead,
    since they don't just trigger a client event.
]]

SelfActionRoutes = {
    announcement     = { perm = 'announcement', event = 'codem-adminmenu:showAnnouncement', takesArg = true },
    revive           = { perm = 'heal',         event = 'codem-adminmenu:healPlayer' },
    heal             = { perm = 'heal',         event = 'codem-adminmenu:healPlayer' },
    invisible        = { perm = 'invisible',    event = 'codem-adminmenu:setInvinsible' },
    noclip           = { perm = 'noclip',       event = 'codem-adminmenu:toggleNoclip' },
    playername       = { perm = 'playername',   event = 'codem-adminmenu:showPlayerName' },
    armor            = { perm = 'armor',        event = 'codem-adminmenu:setArmor' },
    godmode          = { perm = 'godmode',      event = 'codem-adminmenu:setGodmode' },
    devlaser         = { perm = 'devlaser',     event = 'codem-adminmenu:devLaser' },
    showcoords       = { perm = 'showcoords',   event = 'codem-adminmenu:toggleCoords' },
    copyvector3      = { perm = 'copyvector3',  event = 'codem-adminmenu:copyVector' },
    copyvector4      = { perm = 'copyvector4',  event = 'codem-adminmenu:copyVector4' },
    copyxyz          = { perm = 'copyxyz',      event = 'codem-adminmenu:copyXYZ' },
    copyheading      = { perm = 'copyheading',  event = 'codem-adminmenu:copyHeading' },
    cleararea        = { perm = 'cleararea',    event = 'codem-adminmenu:clearArea', needsCoords = true },
    clearvehicle     = { perm = 'clearvehicle', event = 'codem-adminmenu:clearVehicles' },
    repairvehicle    = { perm = 'repairvehicle', event = 'codem-adminmenu:repairVehicle' },
    gastank          = { perm = 'gastank',      event = 'codem-adminmenu:gasTank' },
    givevehicle      = { perm = 'givevehicle',  event = 'codem-adminmenu:spawnCar', takesArg = true },
    takescreenshot   = { perm = 'takescreenshot', event = 'codem-adminmenu:takePicture', takesArg = true },
    giveclothingmenu = { perm = 'giveclothingmenu', event = 'codem-adminmenu:openClothingMenu' },
}
