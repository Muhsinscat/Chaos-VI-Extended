-- Instant effect: spawns an angry biker ("fro_bikbr_m_00") on a chopper ("zombieb")
-- armed with a Wortham W-10 Micro SMG (0x241C85A2) slightly to the right of the player.
local BIKER_MODEL = "fro_bikbr_m_00"
local BIKE_MODEL = "zombieb"
local SMG_HASH = 0x241C85A2         -- Wortham W-10 (Micro SMG, 9mm from weapons.txt — supports drive-by on bikes)

chaos.effect{
    name = "Spawn Angry Biker",
    category = "Peds",
    type = "instant",
    desc = "Spawns a hostile biker on a chopper armed with an SMG right beside you.",
    start = function()
        local me = chaos.player()
        if not me:exists() then return end

        chaos.run(function()
            local spawnPos = ENTITY.GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(me, chaos.vec(2.2, 0.0, 0.0))
            local heading = ENTITY.GET_ENTITY_HEADING(me)

            local bike = chaos.spawnVehicle(BIKE_MODEL, spawnPos, heading)
            local biker = chaos.spawnPed(BIKER_MODEL, spawnPos, heading)

            if not biker or not biker:exists() then return end

            -- Equip Wortham W-10 Micro SMG (0x241C85A2) with full reserve ammo and infinite clip
            if chaos.giveWeapon(biker, SMG_HASH) then
                chaos.wait(0)
                WEAPON.SET_CURRENT_PED_WEAPON(biker, SMG_HASH, true, 0, false, false, 0)
            end
            local ammoType = WEAPON.GET_PED_AMMO_TYPE_FROM_WEAPON(biker, SMG_HASH)
            if ammoType and ammoType ~= 0 then
                WEAPON.SET_PED_AMMO_BY_TYPE(biker, ammoType, 9999, chaos.joaat("ADD_REASON_DEFAULT"))
            end
            WEAPON.SET_PED_INFINITE_AMMO_CLIP(biker, true)
            WEAPON._REFILL_AMMO_IN_CURRENT_PED_WEAPON(biker)
            WEAPON.SET_ALLOW_ANY_WEAPON_DROP(biker, false)

            -- Put the biker onto the chopper if it spawned cleanly
            if bike and bike:exists() then
                VEHICLE.SET_VEHICLE_ON_GROUND_PROPERLY(bike, false, 0, false)
                PED.SET_PED_INTO_VEHICLE(biker, bike, -1)
                VEHICLE.SET_VEHICLE_ENGINE_ON(bike, true, true, false)
                VEHICLE.SET_VEHICLE_FORWARD_SPEED(bike, 14.0, false)
            end

            -- Make hostile and enable drive-by/full-auto SMG combat
            PED.SET_PED_MAX_HEALTH(biker, 300)
            ENTITY.SET_ENTITY_HEALTH(biker, 300, nil, false, false)
            PED.SET_PED_RELATIONSHIP_GROUP_HASH(biker, chaos.joaat("HATES_PLAYER"))
            PED.SET_BLOCKING_OF_NON_TEMPORARY_EVENTS(biker, true)
            PED.SET_PED_KEEP_TASK(biker, true)
            PED.SET_PED_COMBAT_ABILITY(biker, 2)
            PED.SET_PED_COMBAT_MOVEMENT(biker, 2)
            PED.SET_PED_ACCURACY(biker, 80)
            PED.SET_PED_SHOOT_RATE(biker, 100)
            PED.SET_PED_FIRING_PATTERN(biker, chaos.joaat("FIRING_PATTERN_FULL_AUTO"))

            for _, id in ipairs({7, 16, 17, 23, 43}) do
                PED.SET_PED_COMBAT_ATTRIBUTES(biker, id, true)
            end
            for _, id in ipairs({8, 15, 64, 65}) do
                PED.SET_PED_COMBAT_ATTRIBUTES(biker, id, false)
            end

            me = chaos.player()
            if me:exists() then
                PED.REGISTER_TARGET(biker, me, true)
                TASK.TASK_COMBAT_PED(biker, me, 0, 0, 0, 0)
            end
        end)
    end,
}
