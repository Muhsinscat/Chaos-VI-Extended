local nextScan = 0

chaos.effect{
    name = "Aimbot Peds",
    category = "Peds",
    type = "long",
    desc = "Every armed NPC around you has 100% deadeye accuracy.",
    start = function()
        nextScan = 0
    end,
    tick = function()
        local now = chaos.now()
        if now >= nextScan then
            nextScan = now + 0.5
            local me = chaos.player()
            for _, p in ipairs(chaos.pedsWide(150, 60)) do
                if p ~= me and p:exists() and not PED.IS_PED_DEAD_OR_DYING(p, true) then
                    PED.SET_PED_ACCURACY(p, 100)
                    PED.SET_PED_COMBAT_ABILITY(p, 2)
                    PED.SET_PED_SHOOT_RATE(p, 100)
                end
            end
        end
    end,
}
