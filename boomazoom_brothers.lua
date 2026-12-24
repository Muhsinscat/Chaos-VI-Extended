-- Instant effect: puts you and EVERY nearby ped not already on a Boomazoom onto a Boomazoom mobility scooter.
local SCOOTER_MODEL = "mobilityscooter"
local SCOOTER_HASH = chaos.joaat(SCOOTER_MODEL)

chaos.effect{
    name = "Boomazoom Brothers",
    category = "Vehicles",
    type = "instant",
    desc = "Puts you and every nearby pedestrian and driver onto a Boomazoom mobility scooter.",
    start = function()
        local me = chaos.player()
        if not me:exists() then return end

        -- 1. Put the player onto a Boomazoom if not already on one
        local myVeh = chaos.vehicle()
        if not myVeh or not myVeh:exists() or ENTITY.GET_ENTITY_MODEL(myVeh) ~= SCOOTER_HASH then
            if chaos.canSwapVehicle("boomazoom") then
                chaos.swapVehicle("boomazoom")
            end
        end

        -- 2. Collect every nearby human ped not already riding a Boomazoom
        local riders = {}
        local vehiclesToRemove = {}
        local seenVehs = {}

        for _, ped in ipairs(chaos.pedsWide(100, 40)) do
            if ped and ped:exists() and ped ~= me and not PED.IS_PED_A_PLAYER(ped)
                and not PED.IS_PED_DEAD_OR_DYING(ped, true) and PED.IS_PED_HUMAN(ped) then

                local veh = PED.GET_VEHICLE_PED_IS_USING(ped, false)
                local alreadyOnScooter = veh and veh:exists() and ENTITY.GET_ENTITY_MODEL(veh) == SCOOTER_HASH

                if not alreadyOnScooter then
                    local pos = chaos.coords(ped)
                    local heading = ENTITY.GET_ENTITY_HEADING(ped)
                    local speed = 0.0

                    if veh and veh:exists() and veh ~= chaos.vehicle() then
                        heading = ENTITY.GET_ENTITY_HEADING(veh)
                        speed = ENTITY.GET_ENTITY_SPEED(veh)
                        local vKey = tostring(veh)
                        if not seenVehs[vKey] then
                            seenVehs[vKey] = true
                            vehiclesToRemove[#vehiclesToRemove + 1] = veh
                        end
                    end

                    riders[#riders + 1] = {
                        ped = ped,
                        pos = pos,
                        heading = heading,
                        speed = speed,
                    }
                end
            end
        end

        if #riders == 0 then return end

        chaos.run(function()
            -- Remove non-scooter vehicles first so scooters have clear road space
            for _, veh in ipairs(vehiclesToRemove) do
                if veh and veh:exists() then
                    chaos.remove(veh)
                end
            end

            chaos.wait(0)

            -- Spawn a Boomazoom for every ped (both former drivers and sidewalk pedestrians)
            for _, entry in ipairs(riders) do
                local ped = entry.ped
                if ped and ped:exists() and not PED.IS_PED_DEAD_OR_DYING(ped, true) then
                    local gz = chaos.groundZ(chaos.vec(entry.pos.x, entry.pos.y, entry.pos.z + 3.0))
                    local sz = gz and (gz + 0.5) or entry.pos.z

                    local scooter = chaos.spawnVehicle(SCOOTER_MODEL, chaos.vec(entry.pos.x, entry.pos.y, sz), entry.heading)
                    if scooter and scooter:exists() then
                        TASK.CLEAR_PED_TASKS_IMMEDIATELY(ped, false, false)
                        PED.SET_PED_INTO_VEHICLE(ped, scooter, -1)
                        VEHICLE.SET_VEHICLE_ENGINE_ON(scooter, true, true, false)
                        local launchSpeed = (entry.speed > 1.0) and math.min(entry.speed, 14.0) or 8.0
                        VEHICLE.SET_VEHICLE_FORWARD_SPEED(scooter, launchSpeed, false)
                        TASK.TASK_VEHICLE_DRIVE_WANDER(ped, scooter, 14.0, 786603, false)
                    end
                end
            end
        end)
    end,
}
