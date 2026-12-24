-- Spawns cs_mister_mangrove (Skunk Ape) slightly to the right of the player as an armed companion.
local SKUNKAPE_MODEL = "cs_mister_mangrove"

chaos.effect{
    name = "Spawn Companion Skunk Ape",
    category = "Peds",
    type = "instant",
    desc = "Mister Mangrove (the Skunk Ape) spawns beside you as a loyal bodyguard.",
    start = function()
        local me = chaos.player()
        if not me:exists() then return end

        chaos.run(function()
            local spawnPos = ENTITY.GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(me, chaos.vec(1.5, 0.0, 0.0))
            local heading = ENTITY.GET_ENTITY_HEADING(me)

            local ape = chaos.spawnPed(SKUNKAPE_MODEL, spawnPos, heading)
            if not ape or not ape:exists() then
                chaos.log("Companion Skunk Ape: model '" .. SKUNKAPE_MODEL .. "' failed to spawn")
                return
            end

            -- 1. Add Skunk Ape to your player group so he follows you and teleports if left behind
            local group = PED.GET_PED_GROUP_INDEX(me)
            if not PED.DOES_GROUP_EXIST(group) then
                group = PED.CREATE_GROUP(0)
                PED.SET_PED_AS_GROUP_LEADER(me, group, true)
            end
            PED.SET_PED_AS_GROUP_MEMBER(ape, group)
            PED.SET_PED_CAN_TELEPORT_TO_GROUP_LEADER(ape, group, true)
            PED.SET_GROUP_SEPARATION_RANGE(group, 150.0)

            -- 2. Match your relationship group so he stays friendly to you and your allies
            local myRelGroup = PED.GET_PED_RELATIONSHIP_GROUP_HASH(me)
            PED.SET_PED_RELATIONSHIP_GROUP_HASH(ape, myRelGroup)
            PED.SET_PED_RELATIONSHIP_GROUP_DEFAULT_HASH(ape, myRelGroup)

            -- 3. Equip a weapon with infinite clip and boost health/combat stats
            if chaos.giveWeapon(ape, "WEAPON_CARBINERIFLE") then
                chaos.wait(0)
                WEAPON.SET_CURRENT_PED_WEAPON(ape, chaos.joaat("WEAPON_CARBINERIFLE"), true, 0, false, false, 0)
            end
            WEAPON.SET_PED_INFINITE_AMMO_CLIP(ape, true)
            WEAPON.SET_ALLOW_ANY_WEAPON_DROP(ape, false)

            PED.SET_PED_MAX_HEALTH(ape, 800)
            ENTITY.SET_ENTITY_HEALTH(ape, 800, nil, false, false)
            PED.SET_PED_ACCURACY(ape, 85)
            PED.SET_PED_COMBAT_ABILITY(ape, 2)

            for _, id in ipairs({7, 16, 17, 23, 43}) do
                PED.SET_PED_COMBAT_ATTRIBUTES(ape, id, true)
            end
            for _, id in ipairs({8, 15, 64, 65}) do
                PED.SET_PED_COMBAT_ATTRIBUTES(ape, id, false)
            end
        end)
    end,
}
