-- Removes all collision from the player (and their vehicle) so you pass through walls, cars, and people.
local noCollideList = {}
local nextScan = 0

chaos.effect{
    name = "No Collision",
    category = "Player",
    type = "short",
    desc = "You and your vehicle have zero collision—walk and drive straight through everything.",
    start = function()
        noCollideList = {}
        nextScan = 0

        local me = chaos.player()
        local veh = chaos.vehicle()
        if me:exists() then
            ENTITY.SET_ENTITY_COLLISION(me, false, false, false)
            ENTITY.SET_ENTITY_ALPHA(me, 140, false)
        end
        if veh and veh:exists() then
            ENTITY.SET_ENTITY_COLLISION(veh, false, false, false)
            ENTITY.SET_ENTITY_ALPHA(veh, 140, false)
        end
    end,
    tick = function()
        local me = chaos.player()
        if not me:exists() then return end

        local veh = chaos.vehicle()
        local who = chaos.mover()

        -- 1. Keep collision disabled on player and current vehicle
        ENTITY.SET_ENTITY_COLLISION(me, false, false, false)
        ENTITY.SET_ENTITY_ALPHA(me, 140, false)

        if veh and veh:exists() then
            ENTITY.SET_ENTITY_COLLISION(veh, false, false, false)
            ENTITY.SET_ENTITY_ALPHA(veh, 140, false)
        end

        -- 2. Prevent falling through the map floor while collision is disabled
        if who and who:exists() then
            local pos = chaos.coords(who)
            local gz = chaos.groundZ(chaos.vec(pos.x, pos.y, pos.z + 3.0))
            if gz then
                local minZ = gz + chaos.groundOffset(who)
                if minZ > pos.z then
                    local vel = ENTITY.GET_ENTITY_VELOCITY(who)
                    ENTITY.SET_ENTITY_COORDS_NO_OFFSET(who, chaos.vec(pos.x, pos.y, minZ), false, false, false, -1.0)
                    ENTITY.SET_ENTITY_VELOCITY(who, chaos.vec(vel.x, vel.y, math.max(0.0, vel.z)))
                end
            end
        end

        -- 3. Also explicitly disable entity-to-entity collision with nearby cars and peds
        local now = chaos.now()
        if now >= nextScan then
            nextScan = now + 0.35
            for _, v in ipairs(chaos.nearbyVehicles(80, 30)) do
                if v ~= veh and v:exists() then
                    ENTITY.SET_ENTITY_NO_COLLISION_ENTITY(me, v, false)
                    if veh and veh:exists() then
                        ENTITY.SET_ENTITY_NO_COLLISION_ENTITY(veh, v, false)
                    end
                    noCollideList[tostring(v)] = v
                end
            end
            for _, p in ipairs(chaos.nearbyPeds(80, 30)) do
                if p ~= me and p:exists() then
                    ENTITY.SET_ENTITY_NO_COLLISION_ENTITY(me, p, false)
                    if veh and veh:exists() then
                        ENTITY.SET_ENTITY_NO_COLLISION_ENTITY(veh, p, false)
                    end
                end
            end
        end
    end,
    stop = function()
        local me = chaos.player()
        local veh = chaos.vehicle()

        if veh and veh:exists() then
            ENTITY.SET_ENTITY_COLLISION(veh, true, true, false)
            ENTITY.RESET_ENTITY_ALPHA(veh)
        end
        if me:exists() then
            ENTITY.SET_ENTITY_COLLISION(me, true, true, false)
            ENTITY.RESET_ENTITY_ALPHA(me)
        end

        -- Snap cleanly above ground so restoring collision never traps you inside geometry
        local who = chaos.mover()
        if who and who:exists() then
            local pos = chaos.coords(who)
            local gz = chaos.groundZ(chaos.vec(pos.x, pos.y, pos.z + 5.0))
            if gz and gz > pos.z then
                ENTITY.SET_ENTITY_COORDS_NO_OFFSET(
                    who,
                    chaos.vec(pos.x, pos.y, gz + chaos.groundOffset(who)),
                    false, false, false, -1.0
                )
            end
        end

        noCollideList = {}
    end,
}
