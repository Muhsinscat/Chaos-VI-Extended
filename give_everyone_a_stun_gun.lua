-- Instant effect: gives you and everyone around you a Coil Shocker stun gun (0xF591E1D5).
local STUN_GUN_HASH = 0xF591E1D5        -- Coil Shocker (# Special Guns from weapons.txt)

chaos.effect{
    name = "Give Everyone A Stun Gun",
    category = "Peds",
    type = "instant",
    desc = "Equips you and every nearby pedestrian with a Coil Shocker stun gun.",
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
                    if chaos.giveWeapon(ped, STUN_GUN_HASH) then
                        WEAPON.SET_CURRENT_PED_WEAPON(ped, STUN_GUN_HASH, true, 0, false, false, 0)
                    end
                end
            end
        end)
    end,
}
