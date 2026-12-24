-- Makes your current vehicle and every nearby vehicle completely invulnerable while active,
-- then restores normal damageability when the timer ends.
local protectedVehs = {}
local nextScan = 0

local function setVehicleInvulnerable(veh, enabled)
    if not veh or not veh:exists() then return end

    ENTITY.SET_ENTITY_INVINCIBLE(veh, enabled)
    ENTITY.SET_ENTITY_CAN_BE_DAMAGED(veh, not enabled)
    VEHICLE.SET_VEHICLE_CAN_BREAK(veh, not enabled)
    VEHICLE.SET_VEHICLE_CAN_BE_VISIBLY_DAMAGED(veh, not enabled)
    VEHICLE.SET_VEHICLE_TYRES_CAN_BURST(veh, not enabled)
    VEHICLE.SET_DISABLE_VEHICLE_PETROL_TANK_DAMAGE(veh, enabled)
    VEHICLE.SET_DISABLE_VEHICLE_PETROL_TANK_FIRES(veh, enabled)
    VEHICLE.SET_DISABLE_VEHICLE_ENGINE_FIRES(veh, enabled)
    VEHICLE.SET_ALLOW_VEHICLE_EXPLODES_ON_CONTACT(veh, not enabled)
    VEHICLE.SET_VEHICLE_EXPLODES_ON_HIGH_EXPLOSION_DAMAGE(veh, not enabled)
    VEHICLE.SET_VEHICLE_STRONG(veh, enabled)
    VEHICLE.SET_VEHICLE_HAS_STRONG_AXLES(veh, enabled)
    VEHICLE.SET_VEHICLE_HAS_UNBREAKABLE_LIGHTS(veh, enabled)
end

chaos.effect{
    name = "All Vehicles are Invulnerable",
    category = "Vehicles",
    type = "long",
    desc = "Every vehicle around you—including yours—becomes completely indestructible.",
    start = function()
        protectedVehs = {}
        nextScan = 0
    end,
    tick = function()
        local now = chaos.now()
        if now < nextScan then return end
        nextScan = now + 0.4

        local myVeh = chaos.vehicle()
        if myVeh and myVeh:exists() then
            protectedVehs[tostring(myVeh)] = myVeh
            setVehicleInvulnerable(myVeh, true)
        end

        for _, veh in ipairs(chaos.vehiclesWide(160, 60)) do
            if veh and veh:exists() then
                protectedVehs[tostring(veh)] = veh
                setVehicleInvulnerable(veh, true)
            end
        end
    end,
    stop = function()
        for _, veh in pairs(protectedVehs) do
            if veh and veh:exists() then
                setVehicleInvulnerable(veh, false)
            end
        end
        protectedVehs = {}
    end,
}
