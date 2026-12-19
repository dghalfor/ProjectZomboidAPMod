local cmds = {}

-- Saved with the world: slot, seed, kills, zoneKills, startZone, itemChecks.
function cmds.worldData()
    return ModData.getOrCreate("PZArchipelago")
end

return cmds
