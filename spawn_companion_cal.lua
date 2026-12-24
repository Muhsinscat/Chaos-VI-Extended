-- Spawns cs_cal slightly to the left of the player and applies his outfit components.
chaos.effect{
    name = "Spawn Companion Cal",
    category = "Peds",
    type = "instant",
    desc = "Cal spawns beside you as an armed bodyguard.",
    start = function()
        local me = chaos.player()
        if not me:exists() then return end

        chaos.run(function()
            local spawnPos = ENTITY.GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(me, chaos.vec(-1.5, 0.0, 0.0))
            local heading = ENTITY.GET_ENTITY_HEADING(me)

            local cal = chaos.spawnPed("cs_cal", spawnPos, heading)
            if not cal or not cal:exists() then
                return
            end

            -- Apply default outfit variation / refresh components so he spawns dressed
            PERSCHAR._SET_PERSCHAR_OUTFIT(chaos.joaat("cs_cal"), 0)
            PERSCHAR._SET_PERSCHAR_OUTFIT(chaos.joaat("cal"), 0)
            PED.FORCE_PED_AI_AND_ANIMATION_UPDATE(cal, true, true)

            -- 1. Add Cal to your player group
            local group = PED.GET_PED_GROUP_INDEX(me)
            if not PED.DOES_GROUP_EXIST(group) then
                group = PED.CREATE_GROUP(0)
                PED.SET_PED_AS_GROUP_LEADER(me, group, true)
            end
            PED.SET_PED_AS_GROUP_MEMBER(cal, group)
            PED.SET_PED_CAN_TELEPORT_TO_GROUP_LEADER(cal, group, true)
            PED.SET_GROUP_SEPARATION_RANGE(group, 150.0)

            -- 2. Match your relationship group so he stays friendly
            local myRelGroup = PED.GET_PED_RELATIONSHIP_GROUP_HASH(me)
            PED.SET_PED_RELATIONSHIP_GROUP_HASH(cal, myRelGroup)
            PED.SET_PED_RELATIONSHIP_GROUP_DEFAULT_HASH(cal, myRelGroup)

            -- 3. Equip rifle with infinite clip and boost health/combat stats
            if chaos.giveWeapon(cal, "WEAPON_CARBINERIFLE") then
                chaos.wait(0)
                WEAPON.SET_CURRENT_PED_WEAPON(cal, chaos.joaat("WEAPON_CARBINERIFLE"), true, 0, false, false, 0)
            end
            WEAPON.SET_PED_INFINITE_AMMO_CLIP(cal, true)
            WEAPON.SET_ALLOW_ANY_WEAPON_DROP(cal, false)

            PED.SET_PED_MAX_HEALTH(cal, 600)
            ENTITY.SET_ENTITY_HEALTH(cal, 600, nil, false, false)
            PED.SET_PED_ACCURACY(cal, 85)
            PED.SET_PED_COMBAT_ABILITY(cal, 2)

            for _, id in ipairs({7, 16, 17, 23, 43}) do
                PED.SET_PED_COMBAT_ATTRIBUTES(cal, id, true)
            end
            for _, id in ipairs({8, 15, 64, 65}) do
                PED.SET_PED_COMBAT_ATTRIBUTES(cal, id, false)
            end
        end)
    end,
}
