-- Port of GTA V Chaos Mod's "Now This Is Tire Poppin'":
-- Continuously pops and inflates/repairs the tires on every vehicle around you (yours too) every 0.2 seconds.
local TOGGLE_INTERVAL_SEC = 0.2

local nextToggle = 0
local shouldPop = true

chaos.effect{
    name = "Now This Is Some Tire Poppin'",
    category = "Vehicles",
    type = "short",
    desc = "Tires on every vehicle around you—including yours—pop and re-inflate every 0.2 seconds!",
    start = function()
        nextToggle = 0
        shouldPop = true
    end,
    tick = function()
        if chaos.now() < nextToggle then return end
        nextToggle = chaos.now() + TOGGLE_INTERVAL_SEC

        local list = chaos.vehiclesWide(120, 60)
        local mine = chaos.vehicle()
        if mine and mine:exists() then
            list[#list + 1] = mine
        end

        for _, v in ipairs(list) do
            if v and v:exists() then
                VEHICLE.SET_VEHICLE_TYRES_CAN_BURST(v, true)
                for wheel = 0, 5 do
                    if shouldPop then
                        VEHICLE.SET_VEHICLE_TYRE_BURST(v, wheel, true, 1000.0)
                    else
                        VEHICLE.SET_VEHICLE_TYRE_FIXED(v, wheel)
                    end
                end
            end
        end

        shouldPop = not shouldPop
    end,
    stop = function()
        local list = chaos.vehiclesWide(140, 60)
        local mine = chaos.vehicle()
        if mine and mine:exists() then
            list[#list + 1] = mine
        end

        for _, v in ipairs(list) do
            if v and v:exists() then
                for wheel = 0, 5 do
                    VEHICLE.SET_VEHICLE_TYRE_FIXED(v, wheel)
                end
            end
        end
    end,
}
