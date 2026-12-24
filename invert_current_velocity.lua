-- Immediately inverts the player's (or their vehicle's) current velocity using only verified natives.h and README.md calls.
chaos.effect{
    name = "Invert Current Velocity",
    category = "Vehicles",
    type = "instant",
    desc = "Instantly reverses your current momentum—sending you flying backward at full speed.",
    start = function()
        local who = chaos.mover()
        if not who or not who:exists() then return end

        local speed = ENTITY.GET_ENTITY_SPEED(who)
        if 0.5 > speed then return end

        local fwd = ENTITY.GET_ENTITY_FORWARD_VECTOR(who)
        local invVel = chaos.vec(-fwd.x * speed, -fwd.y * speed, -fwd.z * speed)

        if ENTITY.IS_ENTITY_A_VEHICLE(who) then
            VEHICLE.SET_VEHICLE_FORWARD_SPEED(who, -speed, false)
        end
        ENTITY.SET_ENTITY_VELOCITY(who, invVel)
        chaos.push(who, -fwd.x * speed * 2.0, -fwd.y * speed * 2.0, 0.0)
    end,
}
