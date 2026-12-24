-- Crushes the player, nearby NPCs, and nearby vehicles downward with extreme gravity.
local DOWN_FORCE_PED = -45.0       -- strong downward pull on people (higher negative = heavier)
local DOWN_FORCE_VEH = -35.0       -- downward pull on vehicles (scaled by weight via APPLY_FORCE)
local RADIUS = 60.0                -- radius in meters around the player
local peds = {}
local vehs = {}
local nextScan = 0

chaos.effect{
    name = "Extreme Gravity",
    category = "World",
    type = "short",
    conflict = "gravity",          -- prevents overlapping with Low/Zero/Inverted Gravity
    desc = "Gravity becomes crushing: jumping is impossible, vehicles slam to the ground, and falling is lethal.",
    start = function()
        peds = {}
        vehs = {}
        nextScan = 0
        -- Increase global RAGE gravity level (0 = normal, 1 = high, 2 = higher, 3 = zero)
        MISC.SET_GRAVITY_LEVEL(2)
    end,
    tick = function()
        local me = chaos.player()
        if not me:exists() then return end

        -- Refresh nearby peds & vehicles 4 times a second
        local now = chaos.now()
        if now >= nextScan then
            nextScan = now + 0.25
            peds = chaos.nearbyPeds(RADIUS, 40)
            vehs = chaos.nearbyVehicles(RADIUS, 25)
        end

        -- 1. Pull the player downward every frame (skip if inside a vehicle so the car carries the force)
        if not PED.IS_PED_IN_ANY_VEHICLE(me, false, false, false) then
            ENTITY.APPLY_FORCE_TO_ENTITY_CENTER_OF_MASS(
                me, 1,
                chaos.vec(0.0, 0.0, DOWN_FORCE_PED),
                false, false, true, true
            )
        end

        -- 2. Pull nearby NPCs downward
        local pedForce = chaos.vec(0.0, 0.0, DOWN_FORCE_PED)
        for _, p in ipairs(peds) do
            if p ~= me and p:exists() and not PED.IS_PED_IN_ANY_VEHICLE(p, false, false, false) then
                ENTITY.APPLY_FORCE_TO_ENTITY_CENTER_OF_MASS(
                    p, 1,
                    pedForce,
                    false, false, true, true
                )
            end
        end

        -- 3. Pull your current vehicle and nearby vehicles downward
        local mine = chaos.vehicle()
        if mine and mine:exists() then
            ENTITY.APPLY_FORCE_TO_ENTITY_CENTER_OF_MASS(
                mine, 1,
                chaos.vec(0.0, 0.0, DOWN_FORCE_VEH),
                false, false, true, true
            )
        end

        local vehForce = chaos.vec(0.0, 0.0, DOWN_FORCE_VEH)
        for _, v in ipairs(vehs) do
            if v:exists() and v ~= mine then
                ENTITY.APPLY_FORCE_TO_ENTITY_CENTER_OF_MASS(
                    v, 1,
                    vehForce,
                    false, false, true, true
                )
            end
        end
    end,
    stop = function()
        peds = {}
        vehs = {}
        MISC.SET_GRAVITY_LEVEL(0)  -- restore normal world gravity
    end,
}
