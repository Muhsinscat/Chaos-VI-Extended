-- Doubles your vehicle's engine power and boosts top speed while active,
-- then restores normal engine power when the effect ends.
local POWER_MULTIPLIER = 2.0
local TOP_SPEED_BOOST = 100.0

local boostedVehs = {}

local function applyEngineBoost(veh)
    if not veh or not veh:exists() then return end

    boostedVehs[tostring(veh)] = veh
    VEHICLE.SET_VEHICLE_CHEAT_POWER_INCREASE(veh, POWER_MULTIPLIER)
    VEHICLE.MODIFY_VEHICLE_TOP_SPEED(veh, TOP_SPEED_BOOST)
end

chaos.effect{
    name = "2x Vehicle Engine Speed",
    category = "Vehicles",
    type = "long",
    desc = "Doubles your vehicle's engine power and raises its top speed.",
    start = function()
        boostedVehs = {}
        local veh = chaos.vehicle()
        if veh and veh:exists() then
            applyEngineBoost(veh)
        end
    end,
    tick = function()
        local veh = chaos.vehicle()
        if veh and veh:exists() then
            applyEngineBoost(veh)
        end
    end,
    stop = function()
        for _, veh in pairs(boostedVehs) do
            if veh and veh:exists() then
                VEHICLE.SET_VEHICLE_CHEAT_POWER_INCREASE(veh, 1.0)
                VEHICLE.MODIFY_VEHICLE_TOP_SPEED(veh, 0.0)
            end
        end
        boostedVehs = {}
    end,
}
