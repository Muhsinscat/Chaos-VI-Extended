-- Instant effect: gives you and everyone around you the Arras Bullhead special gun (0x9C7767FE).
-- (Closest Special Gun in weapons.txt since no separate speargun hash is listed there.)
local SPEARGUN_HASH = 0x9C7767FE        -- Arras Bullhead (# Special Guns from weapons.txt)

chaos.effect{
    name = "Give Everyone A Speargun",
    category = "Peds",
    type = "instant",
    desc = "Equips you and every nearby pedestrian with an Arras Bullhead.",
    start = function()
        local me = chaos.player()
        if not me:exists() then return end

        local targets = { me }
        for _, p in ipairs(chaos.pedsWide(100, 50)) do
            if p and p:exists() and p ~= me and not PED.IS_PED_DEAD_OR_DYING(p, true) and PED.IS_PED_HUMAN(p) then
                targets[#targets + 1] = p
            end
        end

        chaos.run(function()
            for _, ped in ipairs(targets) do
                if ped and ped:exists() and not PED.IS_PED_DEAD_OR_DYING(ped, true) then
                    if chaos.giveWeapon(ped, SPEARGUN_HASH) then
                        WEAPON.SET_CURRENT_PED_WEAPON(ped, SPEARGUN_HASH, true, 0, false, false, 0)
                    end
                end
            end
        end)
    end,
}
