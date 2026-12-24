-- Turns the player into a flying DZY 200 drone ("dzy200") while active,
-- then puts the player at the drone's exact position when the effect ends.
local DRONE_MODEL = "dzy200"
local active = false
local drone = nil

chaos.effect{
    name = "Droned",
    category = "Player",
    type = "short",
    desc = "Transforms you into a flying DZY 200 drone and drops you right where it was when time runs out.",
    start = function()
        active = true
        drone = nil

        local me = chaos.player()
        if not me:exists() then return end

        chaos.run(function()
            local pos = chaos.coords(me)
            local heading = ENTITY.GET_ENTITY_HEADING(me)

            -- Spawn the DZY 200 drone 8 meters above your position so you launch directly into flight
            local spawned = chaos.spawnVehicle(DRONE_MODEL, chaos.vec(pos.x, pos.y, pos.z + 8.0), heading)
            if not spawned or not spawned:exists() then return end

            if not active then
                chaos.remove(spawned)
                return
            end

            drone = spawned
            ENTITY.SET_ENTITY_INVINCIBLE(drone, true)
            VEHICLE.SET_VEHICLE_ENGINE_ON(drone, true, true, false)
            VEHICLE.SET_VEHICLE_FORWARD_SPEED(drone, 22.0, false)

            -- Put the player inside the drone, hide the ped body, and lock controls into the drone
            PED.SET_PED_INTO_VEHICLE(me, drone, -1)
            ENTITY.SET_ENTITY_VISIBLE(me, false, false)
            chaos.lockIn(true)
            chaos.notify("You are now a DZY 200 drone!")
        end)
    end,
    tick = function()
        if not active then return end
        local me = chaos.player()
        if not me:exists() then return end

        if drone and drone:exists() then
            ENTITY.SET_ENTITY_VISIBLE(me, false, false)
            if not PED.IS_PED_IN_VEHICLE(me, drone, false) then
                PED.SET_PED_INTO_VEHICLE(me, drone, -1)
            end
        end
    end,
    stop = function()
        active = false
        chaos.lockIn(false)

        local me = chaos.player()
        local exactPos = nil
        local exactHeading = nil

        if drone and drone:exists() then
            exactPos = chaos.coords(drone)
            exactHeading = ENTITY.GET_ENTITY_HEADING(drone)
        end

        if me:exists() then
            ENTITY.SET_ENTITY_VISIBLE(me, true, false)
            TASK.CLEAR_PED_TASKS_IMMEDIATELY(me, false, false)

            if exactPos then
                ENTITY.SET_ENTITY_COORDS_NO_OFFSET(me, exactPos, false, false, false, -1.0)
                if exactHeading then
                    ENTITY.SET_ENTITY_HEADING(me, exactHeading)
                end
            end
        end

        if drone and drone:exists() then
            chaos.remove(drone)
        end
        drone = nil
    end,
}
