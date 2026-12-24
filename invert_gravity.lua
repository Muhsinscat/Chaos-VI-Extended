-- Puts you into a regular ragdoll (not knocked out) first, then gives you and everyone around you gentle inverted gravity.
local FLOAT_SPEED = 3.5            -- constant upward speed in m/s (lower = slower float, higher = faster)
local RADIUS = 45.0                -- radius in meters to lift nearby peds and vehicles
local inverted = false
local floaters = {}
local nextScan = 0

chaos.effect{
    name = "Inverted Gravity",
    category = "World",
    type = "short",
    conflict = "gravity",
    desc = "You flop into a ragdoll and everyone and everything around you gently floats into the sky.",
    start = function()
        inverted = false
        floaters = {}
        nextScan = 0

        chaos.run(function()
            local me = chaos.player()
            if not me:exists() then return end

            -- 1. Trigger a normal physics ragdoll on the player (not a knockout)
            PED.SET_PED_CAN_RAGDOLL(me, true)
            chaos.throw(me, chaos.vec(0.0, 0.0, 0.5))
            chaos.wait(350)

            -- 2. Turn off normal gravity and start floating everyone upward
            inverted = true
            chaos.gravity(0)
        end)
    end,
    tick = function()
        if not inverted then return end
        local me = chaos.player()
        if not me:exists() then return end

        -- Keep player in a regular ragdoll (without knocking out) and floating gently upward
        if not PED.IS_PED_RAGDOLL(me) then
            PED.SET_PED_CAN_RAGDOLL(me, true)
            chaos.throw(me, chaos.vec(0.0, 0.0, 0.5))
        end
        ENTITY.SET_ENTITY_VELOCITY(me, chaos.vec(0.0, 0.0, FLOAT_SPEED))

        -- Refresh nearby peds & vehicles 4 times a second
        local now = chaos.now()
        if now >= nextScan then
            nextScan = now + 0.25
            for key, f in pairs(floaters) do
                if not f.e:exists() then
                    floaters[key] = nil
                end
            end

            for _, p in ipairs(chaos.nearbyPeds(RADIUS, 35)) do
                local key = tostring(p)
                if p ~= me and p:exists() and not floaters[key] then
                    ENTITY.SET_ENTITY_HAS_GRAVITY(p, false)
                    PED.SET_PED_CAN_RAGDOLL(p, true)
                    chaos.throw(p, chaos.vec(0.0, 0.0, 1.5))
                    floaters[key] = {e = p, isPed = true}
                end
            end

            for _, v in ipairs(chaos.nearbyVehicles(RADIUS, 20)) do
                local key = tostring(v)
                if v:exists() and not floaters[key] then
                    ENTITY.SET_ENTITY_HAS_GRAVITY(v, false)
                    floaters[key] = {e = v, isPed = false}
                end
            end
        end

        -- Lift every tracked ped and vehicle at the same steady upward speed
        local upVel = chaos.vec(0.0, 0.0, FLOAT_SPEED)
        for _, f in pairs(floaters) do
            if f.e:exists() then
                ENTITY.SET_ENTITY_VELOCITY(f.e, upVel)
            end
        end
    end,
    stop = function()
        inverted = false
        for _, f in pairs(floaters) do
            if f.e:exists() then
                ENTITY.SET_ENTITY_HAS_GRAVITY(f.e, true)
            end
        end
        floaters = {}
        chaos.gravity(1)           -- restores normal gravity with Chaos VI's safe landing
    end,
}
