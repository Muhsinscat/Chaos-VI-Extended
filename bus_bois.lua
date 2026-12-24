-- Instant effect: replaces every nearby non-bus vehicle (parked or driven) with a city Bus ("bus2"),
-- and puts you and every nearby pedestrian onto a bus as well.
local BUS_MODEL = "bus2"
local BUS_HASH = chaos.joaat(BUS_MODEL)

chaos.effect{
    name = "Bus Bois",
    category = "Vehicles",
    type = "instant",
    desc = "Replaces every nearby vehicle with a bus and puts you and every pedestrian behind the wheel.",
    start = function()
        local me = chaos.player()
        if not me:exists() then return end

        local myCurVeh = chaos.vehicle()
        local vehiclesToReplace = {}
        local riders = {}
        local handledPeds = {}

        -- 1. Scan all nearby vehicles (both parked/empty and occupied) that aren't already a bus
        for _, veh in ipairs(chaos.vehiclesWide(140, 45)) do
            if veh and veh:exists() and veh ~= myCurVeh and ENTITY.GET_ENTITY_MODEL(veh) ~= BUS_HASH then
                local occupants = {}
                local driver = VEHICLE.GET_DRIVER_OF_VEHICLE(veh)
                if driver and driver:exists() and driver ~= me and not PED.IS_PED_A_PLAYER(driver) then
                    occupants[#occupants + 1] = driver
                    handledPeds[tostring(driver)] = true
                end

                local maxPassengers = VEHICLE.GET_VEHICLE_MAX_NUMBER_OF_PASSENGERS(veh)
                for seat = 0, maxPassengers - 1 do
                    local pass = VEHICLE.GET_PED_IN_VEHICLE_SEAT(veh, seat)
                    if pass and pass:exists() and pass ~= me and not PED.IS_PED_A_PLAYER(pass) then
                        occupants[#occupants + 1] = pass
                        handledPeds[tostring(pass)] = true
                    end
                end

                vehiclesToReplace[#vehiclesToReplace + 1] = {
                    veh = veh,
                    pos = chaos.coords(veh),
                    heading = ENTITY.GET_ENTITY_HEADING(veh),
                    speed = ENTITY.GET_ENTITY_SPEED(veh),
                    occupants = occupants,
                }
            end
        end

        -- 2. Also collect any remaining nearby pedestrians on foot not already in a bus
        for _, ped in ipairs(chaos.pedsWide(100, 35)) do
            local pKey = tostring(ped)
            if not handledPeds[pKey] and ped and ped:exists() and ped ~= me and not PED.IS_PED_A_PLAYER(ped)
                and not PED.IS_PED_DEAD_OR_DYING(ped, true) and PED.IS_PED_HUMAN(ped) then

                local veh = PED.GET_VEHICLE_PED_IS_USING(ped, false)
                local alreadyInBus = veh and veh:exists() and ENTITY.GET_ENTITY_MODEL(veh) == BUS_HASH

                if not alreadyInBus then
                    handledPeds[pKey] = true
                    riders[#riders + 1] = {
                        ped = ped,
                        pos = chaos.coords(ped),
                        heading = ENTITY.GET_ENTITY_HEADING(ped),
                    }
                end
            end
        end

        chaos.run(function()
            -- 3. Put the player into a bus if not already driving one
            local p = chaos.player()
            if p and p:exists() then
                local curVeh = chaos.vehicle()
                if not curVeh or not curVeh:exists() or ENTITY.GET_ENTITY_MODEL(curVeh) ~= BUS_HASH then
                    local pPos = chaos.coords(p)
                    local pHeading = ENTITY.GET_ENTITY_HEADING(p)
                    local pSpeed = 0.0

                    if curVeh and curVeh:exists() then
                        pPos = chaos.coords(curVeh)
                        pHeading = ENTITY.GET_ENTITY_HEADING(curVeh)
                        pSpeed = ENTITY.GET_ENTITY_SPEED(curVeh)
                        chaos.remove(curVeh)
                        chaos.wait(0)
                    end

                    local gz = chaos.groundZ(chaos.vec(pPos.x, pPos.y, pPos.z + 4.0))
                    local sz = gz and (gz + 1.0) or pPos.z
                    local myBus = chaos.spawnVehicle(BUS_MODEL, chaos.vec(pPos.x, pPos.y, sz), pHeading)
                    if myBus and myBus:exists() then
                        PED.SET_PED_INTO_VEHICLE(p, myBus, -1)
                        VEHICLE.SET_VEHICLE_ENGINE_ON(myBus, true, true, false)
                        if pSpeed > 1.0 then
                            VEHICLE.SET_VEHICLE_FORWARD_SPEED(myBus, pSpeed, false)
                        end
                    end
                end
            end

            -- 4. Remove all nearby non-bus vehicles first
            for _, entry in ipairs(vehiclesToReplace) do
                if entry.veh and entry.veh:exists() then
                    chaos.remove(entry.veh)
                end
            end

            chaos.wait(0)

            -- 5. Spawn a replacement bus where every parked or driven vehicle was
            for _, entry in ipairs(vehiclesToReplace) do
                local gz = chaos.groundZ(chaos.vec(entry.pos.x, entry.pos.y, entry.pos.z + 4.0))
                local sz = gz and (gz + 1.0) or entry.pos.z
                local bus = chaos.spawnVehicle(BUS_MODEL, chaos.vec(entry.pos.x, entry.pos.y, sz), entry.heading)

                if bus and bus:exists() then
                    local driver = entry.occupants[1]
                    if driver and driver:exists() and not PED.IS_PED_DEAD_OR_DYING(driver, true) then
                        TASK.CLEAR_PED_TASKS_IMMEDIATELY(driver, false, false)
                        PED.SET_PED_INTO_VEHICLE(driver, bus, -1)
                        VEHICLE.SET_VEHICLE_ENGINE_ON(bus, true, true, false)
                        local launchSpeed = (entry.speed > 1.0) and math.min(entry.speed, 18.0) or 10.0
                        VEHICLE.SET_VEHICLE_FORWARD_SPEED(bus, launchSpeed, false)
                        TASK.TASK_VEHICLE_DRIVE_WANDER(driver, bus, 18.0, 786603, false)

                        -- Put any passengers from the old car into passenger seats of the same bus
                        for seatIdx = 2, #entry.occupants do
                            local pass = entry.occupants[seatIdx]
                            if pass and pass:exists() and not PED.IS_PED_DEAD_OR_DYING(pass, true) then
                                TASK.CLEAR_PED_TASKS_IMMEDIATELY(pass, false, false)
                                PED.SET_PED_INTO_VEHICLE(pass, bus, seatIdx - 2)
                            end
                        end
                    end
                end
            end

            -- 6. Spawn a bus for every remaining sidewalk pedestrian
            for _, entry in ipairs(riders) do
                local ped = entry.ped
                if ped and ped:exists() and not PED.IS_PED_DEAD_OR_DYING(ped, true) then
                    local gz = chaos.groundZ(chaos.vec(entry.pos.x, entry.pos.y, entry.pos.z + 4.0))
                    local sz = gz and (gz + 1.0) or entry.pos.z

                    local bus = chaos.spawnVehicle(BUS_MODEL, chaos.vec(entry.pos.x, entry.pos.y, sz), entry.heading)
                    if bus and bus:exists() then
                        TASK.CLEAR_PED_TASKS_IMMEDIATELY(ped, false, false)
                        PED.SET_PED_INTO_VEHICLE(ped, bus, -1)
                        VEHICLE.SET_VEHICLE_ENGINE_ON(bus, true, true, false)
                        VEHICLE.SET_VEHICLE_FORWARD_SPEED(bus, 10.0, false)
                        TASK.TASK_VEHICLE_DRIVE_WANDER(ped, bus, 18.0, 786603, false)
                    end
                end
            end
        end)
    end,
}
