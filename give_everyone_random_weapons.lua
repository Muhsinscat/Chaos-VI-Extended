-- Instant effect: gives you and every nearby pedestrian a different random weapon from weapons.txt.
local WEAPONS = {
    -- Pistols
    0x63701876, 0x29EB8AE0, 0x362C337E, 0xB46F4EFE, 0x5875B5DC, 0x58A6DAA2, 0x9FCAD864, 0xA0F6D6A7,
    -- Revolvers
    0x63900E61, 0xB0942FB7, 0x796A1F2A, 0xA96D4140, 0x40C2BFB8,
    -- SMGs
    0x78F78BAD, 0x5EA6E528, 0x3B209582, 0x42A2194A, 0x9B877501, 0xEDDA1BF8, 0x241C85A2, 0x817F229B,
    -- Assault Rifles
    0xD20C3144, 0x298D4E30, 0x1CDD313E, 0x01B42DD9, 0x5DD5E66D, 0xB371B958,
    -- Rifles
    0xE685E32F, 0xACBF3E81, 0xCF339C0D, 0x77080F3E, 0x5694B416,
    -- Shotguns
    0x73C0E6BD, 0xF238661C, 0x2E40179C, 0xA4C51AAE, 0x218CBD7D, 0x8A47693C,
    0x62315124, 0x6EE185AC, 0xDD26FA33, 0x3A7F4DE1, 0xF6A49C8C,
    -- Sniper Rifles
    0xF6F083A9, 0x2F824957, 0x13A8DC79, 0x3DB03763, 0xC4E9D4ED,
    -- Machine Guns
    0xD1882243, 0xF2FB85F4,
    -- Launchers
    0x7115D13A, 0x1FEF3CBD, 0x9A605B86,
    -- Special Guns
    0x9C7767FE, 0xCECD88AB, 0xF591E1D5,
    -- Throwables
    0x82ACE2D4, 0xC24E18BF, 0x517AB3F0, 0x25EAE03C,
    -- Knives & Blades
    0x8D6185FC, 0x98E79C22, 0xD5B28DE0, 0x4969611C, 0xEC26DA4A, 0xBB98E9A9,
    0x1F1A340C, 0x6B992EEE, 0xED6E6008, 0xA17B7528, 0x3DEF9F33, 0x8A545EC9,
    -- Bats, Clubs & Tools
    0xA856495A, 0x29E48687, 0x304358ED, 0xE9578D10, 0x3BB4EDF6, 0xD39BACD9,
    0x72E7B75C, 0x2EDAFB4B, 0x2ADA4BA0, 0x25DCBACC, 0xFB1F3128, 0x027DF103, 0x44B3E022, 0x535741A4,
    -- Sports & Toys
    0x665A20B5, 0x300AEA9F, 0x0208AC5F, 0x7B806ACE, 0xC35C9BF1, 0x48281305,
}

chaos.effect{
    name = "Give Everyone Random Weapons",
    category = "Peds",
    type = "instant",
    desc = "Gives you and every nearby pedestrian a completely random weapon.",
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
                    local pick = WEAPONS[math.random(#WEAPONS)]
                    if chaos.giveWeapon(ped, pick) then
                        WEAPON.SET_CURRENT_PED_WEAPON(ped, pick, true, 0, false, false, 0)
                    end
                end
            end
        end)
    end,
}
