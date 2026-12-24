-- Port of GTA V Chaos Mod's "Peds Drive-By Player":
-- Arms every nearby NPC driver and passenger with a drive-by SMG/pistol and orders them to chase
-- and shoot at the player from their vehicles while active.
local DRIVEBY_WEAPONS = {
    0x241C85A2, -- Wortham W-10 (Micro SMG, 9mm from weapons.txt)
    0x9FCAD864, -- Schlamm DRX (Tactical Pistol, 9mm from weapons.txt)
    0x58A6DAA2, -- Klose K17 MCD (Automatic Pistol, 9mm from weapons.txt)
}

local armedShooters = {}
local nextScan = 0

local function armVehicleOccupant(ped, veh, isDriver, me)
    if not ped or not ped:exists() or PED.IS_PED_DEAD_OR_DYING(ped, true) then return end

    local key = tostring(ped)
    local isNew = (armedShooters[key] == nil)
    armedShooters[key] = { ped = ped, veh = veh, isDriver = isDriver }

    if isNew then
        local gun = DRIVEBY_WEAPONS[math.random(#DRIVEBY_WEAPONS)]
        chaos.run(function()
            if not ped:exists() or PED.IS_PED_DEAD_OR_DYING(ped, true) then return end
            if chaos.giveWeapon(ped, gun) then
                WEAPON.SET_CURRENT_PED_WEAPON(ped, gun, true, 0, false, false, 0)
            end
            WEAPON.SET_PED_INFINITE_AMMO_CLIP(ped, true)
            WEAPON.SET_ALLOW_ANY_WEAPON_DROP(ped, false)
        end)
    end

    PED.SET_BLOCKING_OF_NON_TEMPORARY_EVENTS(ped, true)
    PED.SET_PED_KEEP_TASK(ped, true)
    PED.SET_PED_RELATIONSHIP_GROUP_HASH(ped, chaos.joaat("HATES_PLAYER"))
    PED.SET_PED_COMBAT_ABILITY(ped, 2)
    PED.SET_PED_ACCURACY(ped, 65)
    PED.SET_PED_SHOOT_RATE(ped, 100)
    PED.SET_PED_FIRING_PATTERN(ped, chaos.joaat("FIRING_PATTERN_FULL_AUTO"))

    -- Enable drive-by shooting attributes (7 = can drive-by, 16/17 = aggressive pursuit, 43 = fight in vehicles)
    for _, attr in ipairs({ 7, 16, 17, 23, 43 }) do
        PED.SET_PED_COMBAT_ATTRIBUTES(ped, attr, true)
    end

    PED.REGISTER_TARGET(ped, me, true)

    if isDriver and veh and veh:exists() then
        VEHICLE.SET_VEHICLE_ENGINE_ON(veh, true, true, false)
        TASK.TASK_VEHICLE_CHASE(ped, me)
        TASK.SET_TASK_VEHICLE_CHASE_BEHAVIOR_FLAG(ped, 1, true)
        TASK.SET_TASK_VEHICLE_CHASE_IDEAL_PURSUIT_DISTANCE(ped, 12.0)
        TASK.TASK_DRIVE_BY(ped, me, nil, chaos.vec(0.0, 0.0, 0.0), 180.0, 100, true, chaos.joaat("FIRING_PATTERN_FULL_AUTO"))
    else
        TASK.TASK_DRIVE_BY(ped, me, nil, chaos.vec(0.0, 0.0, 0.0), 180.0, 100, true, chaos.joaat("FIRING_PATTERN_FULL_AUTO"))
    end
end

chaos.effect{
    name = "Peds Drive-By Player",
    category = "Peds",
    type = "long",
    desc = "Every nearby driver and passenger pulls out a drive-by weapon and chases you down!",
    start = function()
        armedShooters = {}
        nextScan = 0
        chaos.notify("Peds Drive-By Player: Watch out for traffic!")
    end,
    tick = function()
        local me = chaos.player()
        if not me:exists() then return end

        local myVeh = chaos.vehicle()
        local now = chaos.now()

        if now >= nextScan then
            nextScan = now + 0.75

            for _, veh in ipairs(chaos.vehiclesWide(150, 45)) do
                if veh and veh:exists() and veh ~= myVeh and VEHICLE.IS_VEHICLE_DRIVEABLE(veh, false, false) then
                    local driver = VEHICLE.GET_DRIVER_OF_VEHICLE(veh)
                    if driver and driver:exists() and driver ~= me and not PED.IS_PED_A_PLAYER(driver)
                        and not PED.IS_PED_DEAD_OR_DYING(driver, true) then
                        armVehicleOccupant(driver, veh, true, me)
                    end

                    local maxPassengers = VEHICLE.GET_VEHICLE_MAX_NUMBER_OF_PASSENGERS(veh)
                    for seat = 0, maxPassengers - 1 do
                        local pass = VEHICLE.GET_PED_IN_VEHICLE_SEAT(veh, seat)
                        if pass and pass:exists() and pass ~= me and not PED.IS_PED_A_PLAYER(pass)
                            and not PED.IS_PED_DEAD_OR_DYING(pass, true) then
                            armVehicleOccupant(pass, veh, false, me)
                        end
                    end
                end
            end
        end
    end,
    stop = function()
        for _, entry in pairs(armedShooters) do
            local ped = entry.ped
            local veh = entry.veh
            if ped and ped:exists() and not PED.IS_PED_DEAD_OR_DYING(ped, true) then
                PED.SET_BLOCKING_OF_NON_TEMPORARY_EVENTS(ped, false)
                PED.SET_PED_KEEP_TASK(ped, false)
                PED.SET_PED_RELATIONSHIP_GROUP_HASH(ped, chaos.joaat("CIVMALE"))
                TASK.CLEAR_PED_TASKS(ped, false, false)

                if entry.isDriver and veh and veh:exists() and VEHICLE.GET_DRIVER_OF_VEHICLE(veh) == ped then
                    TASK.TASK_VEHICLE_DRIVE_WANDER(ped, veh, 18.0, 786603, false)
                end
            end
        end
        armedShooters = {}
    end,
}
