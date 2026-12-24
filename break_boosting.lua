local VEH_BRAKE = chaos.joaat("INPUT_VEH_BRAKE")
local VEH_HANDBRAKE = chaos.joaat("INPUT_VEH_HANDBRAKE")
local BOOST_FORCE = 48.0           -- strong enough to overcome brake/handbrake calipers and rocket forward
local MAX_SPEED = 65.0

chaos.effect{
    name = "Boost Braking",
    category = "Vehicles",
    type = "short",
    desc = "Hitting the brakes or handbrake rockets your vehicle straight forward.",
    tick = function()
        local veh = chaos.vehicle()
        if not veh or not veh:exists() then return end

        local braking = PAD.IS_CONTROL_PRESSED(0, VEH_BRAKE)
            or PAD.GET_CONTROL_UNBOUND_NORMAL(0, VEH_BRAKE) > 0.1
            or PAD.IS_CONTROL_PRESSED(0, VEH_HANDBRAKE)
            or PAD.GET_CONTROL_UNBOUND_NORMAL(0, VEH_HANDBRAKE) > 0.1

        if braking and VEHICLE.IS_VEHICLE_ON_ALL_WHEELS(veh) then
            PAD.DISABLE_CONTROL_ACTION(0, VEH_BRAKE, true)
            PAD.DISABLE_CONTROL_ACTION(0, VEH_HANDBRAKE, true)
            VEHICLE.SET_VEHICLE_HANDBRAKE(veh, false)

            local curSpeed = ENTITY.GET_ENTITY_SPEED(veh)
            if curSpeed < MAX_SPEED then
                -- In this GTA VI build, -fwd is the true nose-forward vector
                local fwd = ENTITY.GET_ENTITY_FORWARD_VECTOR(veh)
                ENTITY.APPLY_FORCE_TO_ENTITY_CENTER_OF_MASS(
                    veh, 1,
                    chaos.vec(-fwd.x * BOOST_FORCE, -fwd.y * BOOST_FORCE, 0.0),
                    false, false, true, true
                )
            end
        end
    end,
}
