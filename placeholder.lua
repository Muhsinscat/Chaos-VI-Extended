-- Port of GTA V Chaos Mod's "Smoke Trails":
-- Leaves a continuous trail of billowing smoke behind the player and their vehicle as they move.
local MIN_MOVE_DIST_SQ = 1.4 * 1.4
local TRAIL_LIFETIME = 2.4

local activeFires = {}
local lastTrailPos = nil

local function cleanupExpiredSmoke(now)
    for i = #activeFires, 1, -1 do
        local entry = activeFires[i]
        if now >= entry.expireAt then
            FIRE.STOP_FIRE_IN_RANGE(entry.pos, 2.2)
            table.remove(activeFires, i)
        end
    end
end

chaos.effect{
    name = "Smoke Trails",
    category = "Player",
    type = "long",
    desc = "Leaves a thick, billowing trail of smoke behind you and your vehicle wherever you go.",
    start = function()
        activeFires = {}
        lastTrailPos = nil

        local me = chaos.player()
        if me:exists() then
            ENTITY.SET_ENTITY_PROOFS(me, 32, true)
        end
        local veh = chaos.vehicle()
        if veh and veh:exists() then
            VEHICLE.SET_DISABLE_VEHICLE_ENGINE_FIRES(veh, true)
            VEHICLE.SET_DISABLE_VEHICLE_PETROL_TANK_FIRES(veh, true)
        end
    end,
    tick = function()
        local now = chaos.now()
        cleanupExpiredSmoke(now)

        local me = chaos.player()
        if not me:exists() then return end

        local who = chaos.mover()
        local isVeh = (who ~= me)
        local trailPos = isVeh
            and ENTITY.GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(who, chaos.vec(0.0, -2.6, -0.35))
            or ENTITY.GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(me, chaos.vec(0.0, -0.8, -0.85))

        if lastTrailPos then
            local dx = trailPos.x - lastTrailPos.x
            local dy = trailPos.y - lastTrailPos.y
            local dz = trailPos.z - lastTrailPos.z
            if MIN_MOVE_DIST_SQ > (dx * dx + dy * dy + dz * dz) then
                return
            end
        end

        lastTrailPos = trailPos

        -- Keep player and vehicle fireproof while spawning the billowing smoke puffs behind them
        ENTITY.SET_ENTITY_PROOFS(me, 32, true)
        if isVeh and who:exists() then
            VEHICLE.SET_DISABLE_VEHICLE_ENGINE_FIRES(who, true)
            VEHICLE.SET_DISABLE_VEHICLE_PETROL_TANK_FIRES(who, true)
        end

        FIRE.START_SCRIPT_FIRE(trailPos, 0.25, 0, 1.0, 0)
        activeFires[#activeFires + 1] = {
            pos = trailPos,
            expireAt = now + TRAIL_LIFETIME,
        }
    end,
    stop = function()
        for _, entry in ipairs(activeFires) do
            FIRE.STOP_FIRE_IN_RANGE(entry.pos, 3.0)
        end
        activeFires = {}
        lastTrailPos = nil

        local me = chaos.player()
        if me:exists() then
            ENTITY.SET_ENTITY_PROOFS(me, 32, false)
        end
        local veh = chaos.vehicle()
        if veh and veh:exists() then
            VEHICLE.SET_DISABLE_VEHICLE_ENGINE_FIRES(veh, false)
            VEHICLE.SET_DISABLE_VEHICLE_PETROL_TANK_FIRES(veh, false)
        end
    end,
}
