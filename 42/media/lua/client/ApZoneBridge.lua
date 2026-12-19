local cmds  = require("apcmds")

local M = {}

local function say(text)
    local p = getPlayer()
    if p then p:addLineChatElement(text) end
end

-- "Map of <zone>" items arrive from Java as OnApMapReceived(zone)
local function onMapReceived(name)
    local ok, info = zones.unlock(tostring(name or ""):match("^%s*(.-)%s*$"))
    say(ok and ("Zone unlocked: " .. info) or tostring(info))
end

-- Re-send every per-zone kill count we know of. Java only sends checks that are still missing, so this is safe.
local function resendZoneKills(wd)
    for zone, count in pairs(wd.zoneKills or {}) do
        if count and count > 0 then apSend("ZONEKILL:" .. zone .. ":" .. tostring(count)) end
    end
end

local function onLinked(seed)
    local wd = cmds.worldData()
    local slot = apLoginField and apLoginField("slot") or nil
    if slot == "" then slot = nil end

    if not wd.slot and slot then
        wd.slot = slot
        if seed and seed ~= "" then wd.seed = seed end
    elseif wd.slot and slot and wd.slot ~= slot then
        say("This world is linked to Archipelago slot " .. tostring(wd.slot))
    end
    if not wd.slot then return end -- nothing to link to yet

    -- Zone kill counts rebuilt from checked locations; a zone this world already counted is left alone.
    wd.zoneKills = wd.zoneKills or {}
    for zone, count in string.gmatch(apZoneBaseline(), "([^=,]+)=(%d+)") do
        if wd.zoneKills[zone] == nil then wd.zoneKills[zone] = tonumber(count) end
    end

    local start = apStartZone()
    if start and start ~= "" then zones.setStart(start, getPlayer()) end

    resendZoneKills(wd)

    zones.pendingSync = false
    zones.sync()
end

Events.OnApMapReceived.Add(onMapReceived)
Events.OnApConnected.Add(function(seed) onLinked(seed) end)
Events.OnApOffline.Add(function() onLinked(nil) end)

return M
