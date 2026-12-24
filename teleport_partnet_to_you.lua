-- Instant effect: teleports your secondary player partner (Jason or Lucia) to your location
-- (into a free passenger seat if you're driving, or right beside you on foot).
local function putInFreePassengerSeat(ped, veh)
    if not veh or not veh:exists() then return false end
    local maxPassengers = VEHICLE.GET_VEHICLE_MAX_NUMBER_OF_PASSENGERS(veh)
    for seat = 0, maxPassengers - 1 do
        if VEHICLE.IS_VEHICLE_SEAT_FREE(veh, seat) then
            PED.SET_PED_INTO_VEHICLE(ped, veh, seat)
            return true
        end
    end
    return false
end

chaos.effect{
    name = "Teleport Partner to You",
    category = "Player",
    type = "instant",
    desc = "Warps Jason or Lucia straight to your side (or into your passenger seat).",
    start = function()
        local me = chaos.player()
        if not me:exists() then return end

        local partner = PLAYER.VI_GET_SECONDARY_PLAYER_PED()
        if not partner or not partner:exists() or partner == me then return end

        TASK.CLEAR_PED_TASKS_IMMEDIATELY(partner, false, false)

        local myVeh = chaos.vehicle()
        if myVeh and myVeh:exists() and putInFreePassengerSeat(partner, myVeh) then
            return
        end

        local spawnPos = ENTITY.GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(me, chaos.vec(1.5, 0.0, 0.0))
        local gz = chaos.groundZ(chaos.vec(spawnPos.x, spawnPos.y, spawnPos.z + 4.0))
        local z = gz and (gz + 1.0) or spawnPos.z
        local heading = ENTITY.GET_ENTITY_HEADING(me)

        ENTITY.SET_ENTITY_COORDS_NO_OFFSET(partner, chaos.vec(spawnPos.x, spawnPos.y, z), false, false, false, -1.0)
        ENTITY.SET_ENTITY_HEADING(partner, heading)
    end,
}
