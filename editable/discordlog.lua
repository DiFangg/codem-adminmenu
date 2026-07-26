--[[
    Never shipped with this copy. config/config.lua doesn't define a Discord webhook URL
    anywhere for this resource, so nothing was invented here - this prints admin actions to
    the server console instead. Set Config.DiscordWebhook in config/config.lua and this will
    start posting there automatically.
]]

---@param action string
---@param adminName string
---@param targetName string?
---@param details table?
function DiscordLog(action, adminName, targetName, details)
    local webhook = Config.DiscordWebhook

    if not webhook or webhook == '' then
        print(('[codem-adminmenu] %s | admin: %s | target: %s | %s'):format(action, adminName, targetName or '-', json.encode(details or {})))
        return
    end

    local fields = {
        { name = 'Admin', value = adminName, inline = true },
    }
    if targetName then
        fields[#fields + 1] = { name = 'Target', value = targetName, inline = true }
    end
    for key, value in pairs(details or {}) do
        fields[#fields + 1] = { name = tostring(key), value = tostring(value), inline = true }
    end

    PerformHttpRequest(webhook, function() end, 'POST', json.encode({
        embeds = {
            {
                title = action,
                color = 15158332,
                fields = fields,
                timestamp = os.date('!%Y-%m-%dT%H:%M:%SZ'),
            },
        },
    }), { ['Content-Type'] = 'application/json' })
end
