-- Forces the player to exit their current vehicle even while moving, without diving or ragdolling.
chaos.effect{
    name = "Exit Vehicle",
    category = "Vehicles",
    type = "instant",
    usable = function()
        local v = chaos.vehicle()
        return v ~= nil and v:exists()
    end,
    desc = "Your character immediately gets out of the vehicle, even while moving.",
    start = function()
        local me = chaos.player()
        local veh = chaos.vehicle()
        if not me:exists() or not veh or not veh:exists() then return end

        VEHICLE.SET_VEHICLE_DOORS_LOCKED(veh, 1)

        -- Flag 256 = open door and step out immediately without waiting for the vehicle to stop
        TASK.TASK_LEAVE_VEHICLE(me, veh, 256, 0)

        -- Fallback: if the vehicle is moving too fast for the door animation to trigger,
        -- place the player standing cleanly beside the left door without ragdolling
        chaos.run(function()
            chaos.wait(120)
            me = chaos.player()
            if me:exists() and PED.IS_PED_IN_ANY_VEHICLE(me, false, false, false) then
                local sidePos = ENTITY.GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(veh, chaos.vec(-1.7, 0.0, 0.2))
                local gz = chaos.groundZ(chaos.vec(sidePos.x, sidePos.y, sidePos.z + 2.0))
                if gz then
                    sidePos = chaos.vec(sidePos.x, sidePos.y, gz + 1.0)
                end
                TASK.CLEAR_PED_TASKS_IMMEDIATELY(me, false, false)
                ENTITY.SET_ENTITY_COORDS_NO_OFFSET(me, sidePos, false, false, false, -1.0)
            end
        end)
    end,
}
