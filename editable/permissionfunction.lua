--[[
    Never shipped with this copy. Central permission gate every other server file calls
    before doing anything privileged.

    Two layers:
    1. Bootstrap admins - anyone qbx_core already considers an admin via ACE
       (Config.AdminPermissions-style groups: 'admin', 'god', matching the ACE group names
       already used elsewhere in this codebase, e.g. codem-billingv2's Config.AdminPermissions)
       implicitly has every permission in Config.AllowPermission ('allpermission').
    2. Granular grants - the "Give Permission" feature in the menu (Config.AllowPermission
       list, PermissionData event) lets a bootstrap admin hand out ONE specific named
       permission (e.g. just 'revive') to a specific player, persisted in
       codem_adminmenu_permissions so it survives reconnects. Nothing in this resource
       referenced an existing permissions table, so this is a new one.
]]

local QBCore = exports['qb-core']:GetCoreObject()

-- ACE groups that make someone a full bootstrap admin. Mirrors the same convention as
-- Config.AdminPermissions in the sibling codem-billingv2 resource.
local BootstrapGroups = { 'admin', 'god', 'superadmin' }

CreateThread(function()
    MySQL.query([[
        CREATE TABLE IF NOT EXISTS `codem_adminmenu_permissions` (
            `identifier` varchar(60) NOT NULL,
            `permission` varchar(50) NOT NULL,
            `granted_by` varchar(60) DEFAULT NULL,
            `granted_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY (`identifier`, `permission`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
    ]])
end)

---@param source number
---@return boolean
function IsBootstrapAdmin(source)
    for _, group in ipairs(BootstrapGroups) do
        if QBCore.Functions.HasPermission(source, group) then return true end
    end
    return false
end

---@param source number
---@param permission string permission name, matching an entry in Config.AllowPermission
---@return boolean
function HasAdminPermission(source, permission)
    if IsBootstrapAdmin(source) then return true end

    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return false end

    local row = MySQL.single.await(
        'SELECT 1 FROM codem_adminmenu_permissions WHERE identifier = ? AND (permission = ? OR permission = "allpermission")',
        { Player.PlayerData.citizenid, permission }
    )
    return row ~= nil
end

---Returns every permission name (including 'allpermission' for bootstrap admins) the
---player currently holds, keyed by name - used to populate the menu's own checkbox state.
---@param source number
---@return table<string, boolean>
function GetAdminPermissions(source)
    local perms = {}
    if IsBootstrapAdmin(source) then
        perms['allpermission'] = true
        return perms
    end

    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return perms end

    local rows = MySQL.query.await('SELECT permission FROM codem_adminmenu_permissions WHERE identifier = ?', { Player.PlayerData.citizenid })
    for _, row in ipairs(rows) do
        perms[row.permission] = true
    end
    return perms
end

---@param granterSource number
---@param targetIdentifier string citizenid
---@param permission string
function GrantAdminPermission(granterSource, targetIdentifier, permission)
    local granter = QBCore.Functions.GetPlayer(granterSource)
    MySQL.query('INSERT IGNORE INTO codem_adminmenu_permissions (identifier, permission, granted_by) VALUES (?, ?, ?)',
        { targetIdentifier, permission, granter and granter.PlayerData.citizenid or nil })
end

---@param targetIdentifier string citizenid
---@param permission string
function RevokeAdminPermission(targetIdentifier, permission)
    MySQL.query('DELETE FROM codem_adminmenu_permissions WHERE identifier = ? AND permission = ?', { targetIdentifier, permission })
end
