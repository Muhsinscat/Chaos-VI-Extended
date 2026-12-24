-- Makes all nearby pedestrians stop their cars, exit, follow you, and pull you out of your vehicle.
local followers = {}
local nextScan = 0

chaos.effect{
    name = "You are Famous",
    category = "Peds",
    type = "long",
    conflict = "peds",
    desc = "Everyone nearby abandons their cars, chases you, and drags you out of your vehicle.",
    start = function()
        followers = {}
        nextScan = 0
    end,
    tick = function()
        local me = chaos.player()
        if not me:exists() then return end

        local now = chaos.now()
        if now >= nextScan then
            nextScan = now + 0.75
            local mine = chaos.vehicle()
            local myPos = chaos.coords(me)

            -- Keep your vehicle doors unlocked so followers can pull you out
            if mine and mine:exists() then
                VEHICLE.SET_VEHICLE_DOORS_LOCKED(mine, 1)
            end

            for _, p in ipairs(chaos.nearbyPeds(140, 45)) do
                if p ~= me and p:exists() and not PED.IS_PED_DEAD_OR_DYING(p, true) then
                    local inMyCar = mine and PED.IS_PED_IN_VEHICLE(p, mine, false, false, false)
                    if not inMyCar then
                        followers[tostring(p)] = p
                        PED.SET_BLOCKING_OF_NON_TEMPORARY_EVENTS(p, true)
                        PED.SET_PED_COMBAT_ATTRIBUTES(p, 7, true) -- allow jacking/combat actions

                        if PED.IS_PED_IN_ANY_VEHICLE(p, false, false, false) then
                            -- Stop traffic vehicles and make drivers/passengers exit immediately
                            local veh = PED.GET_VEHICLE_PED_IS_USING(p, false)
                            if veh and veh:exists() then
                                VEHICLE.SET_VEHICLE_FORWARD_SPEED(veh, 0.0, false)
                                VEHICLE.SET_VEHICLE_HANDBRAKE(veh, true)
                            end
                            TASK.TASK_LEAVE_ANY_VEHICLE(p, 0, 256)
                        elseif mine and mine:exists() then
                            -- Player is in a vehicle: sprint up and pull the player out of the driver's seat (-1)
                            local pPos = chaos.coords(p)
                            local dx, dy = myPos.x - pPos.x, myPos.y - pPos.y
                            local dist = math.sqrt(dx * dx + dy * dy)

                            if 12.0 > dist then
                                if not PED.IS_PED_GETTING_INTO_A_VEHICLE(p) then
                                    TASK.TASK_ENTER_VEHICLE(p, mine, 10000, -1, 3.0, 1)
                                end
                            else
                                TASK.TASK_FOLLOW_TO_OFFSET_OF_ENTITY(
                                    p, me,
                                    chaos.vec(-1.2, 0.0, 0.0),
                                    3.0, -1, 2.0, true
                                )
                            end
                        else
                            -- Player is on foot: jog after the player closely
                            TASK.TASK_FOLLOW_TO_OFFSET_OF_ENTITY(
                                p, me,
                                chaos.vec(0.0, -1.5, 0.0),
                                2.8, -1, 2.5, true
                            )
                        end
                    end
                end
            end
        end
    end,
    stop = function()
        for _, p in pairs(followers) do
            if p and p:exists() then
                PED.SET_BLOCKING_OF_NON_TEMPORARY_EVENTS(p, false)
                TASK.CLEAR_PED_TASKS(p, false, false)
            end
        end
        followers = {}
    end,
}
