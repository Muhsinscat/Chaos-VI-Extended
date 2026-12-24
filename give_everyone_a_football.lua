-- Instant effect: gives you and everyone around you a Football (0x300AEA9F).
local FOOTBALL_HASH = 0x300AEA9F        -- Football (# Sports & Toys from weapons.txt)

chaos.effect{
    name = "Give Everyone A Football",
    category = "Peds",
    type = "instant",
    desc = "Equips you and every nearby pedestrian with a football.",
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
                    if chaos.giveWeapon(ped, FOOTBALL_HASH) then
                        WEAPON.SET_CURRENT_PED_WEAPON(ped, FOOTBALL_HASH, true, 0, false, false, 0)
                    end
                end
            end
        end)
    end,
}
