-- Spawns cs_jimmy_de_santa slightly to the left of the player armed with a Hauners H-AT (0x1FEF3CBD).
chaos.effect{
    name = "Spawn Griefer Jimmy",
    category = "Peds",
    type = "instant",
    desc = "Jimmy De Santa spawns beside you with a Hauners H-AT and opens fire.",
    start = function()
        local me = chaos.player()
        if not me:exists() then return end

        chaos.run(function()
            local spawnPos = ENTITY.GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(me, chaos.vec(-1.8, 0.0, 0.0))
            local heading = ENTITY.GET_ENTITY_HEADING(me)

            local jimmy = chaos.spawnPed("cs_jimmy_de_santa", spawnPos, heading)
            if not jimmy or not jimmy:exists() then
                chaos.log("Griefer Jimmy: model 'cs_jimmy_de_santa' failed to spawn")
                return
            end

            -- 1. Give Hauners H-AT (0x1FEF3CBD) and wait 1 frame so it equips cleanly
            if chaos.giveWeapon(jimmy, 0x1FEF3CBD) then
                chaos.wait(0)
                WEAPON.SET_CURRENT_PED_WEAPON(jimmy, 0x1FEF3CBD, true, 0, false, false, 0)
            end
            WEAPON.SET_PED_INFINITE_AMMO_CLIP(jimmy, true)
            WEAPON.SET_ALLOW_ANY_WEAPON_DROP(jimmy, false)

            -- 2. Boost health, accuracy, and disable flee/overwhelmed flags
            PED.SET_PED_MAX_HEALTH(jimmy, 600)
            ENTITY.SET_ENTITY_HEALTH(jimmy, 600, nil, false, false)
            PED.SET_PED_ACCURACY(jimmy, 90)
            PED.SET_PED_COMBAT_ABILITY(jimmy, 2)
            PED.SET_BLOCKING_OF_NON_TEMPORARY_EVENTS(jimmy, true)
            PED.SET_PED_KEEP_TASK(jimmy, true)

            for _, id in ipairs({7, 16, 17, 23, 43}) do
                PED.SET_PED_COMBAT_ATTRIBUTES(jimmy, id, true)
            end
            for _, id in ipairs({8, 15, 64, 65}) do
                PED.SET_PED_COMBAT_ATTRIBUTES(jimmy, id, false)
            end

            -- 3. Re-fetch player in case of character swap during spawn and lock combat target
            me = chaos.player()
            if me:exists() then
                PED.REGISTER_TARGET(jimmy, me, true)
                TASK.TASK_COMBAT_PED(jimmy, me, 0, 0, 0, 0)
            end
        end)
    end,
}
