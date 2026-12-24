-- Port of GTA V Chaos Mod's "Need for Speed": target MPH set to 40% of each vehicle's max speed,
-- with a 10s bomb timer that arms once you are seated with the engine started, drains below target speed,
-- slowly recovers above it, and detonates immediately if you exit once armed!
local SPEED_SHARE = 0.40            -- 40% of the vehicle's estimated max speed
local MIN_FLOOR_MPS = 6.71          -- 15 MPH minimum floor for extremely slow vehicles
local MPS_TO_MPH = 2.23694

local MAX_TIMER_SEC = 10.0
local RECOVERY_RATE = 0.5

local timerLeft = MAX_TIMER_SEC
local lastVeh = nil
local lastShownSec = 10
local explodedThisVeh = false
local engineArmed = false
local seatHoldSec = 0.0
local targetSpeedMps = 15.65
local targetSpeedMph = 35

local function computeVehicleThreshold(veh)
    local estMax = VEHICLE.GET_VEHICLE_ESTIMATED_MAX_SPEED(veh)
    if estMax and estMax > 1.0 then
        targetSpeedMps = math.max(MIN_FLOOR_MPS, estMax * SPEED_SHARE)
    else
        targetSpeedMps = 15.65
    end
    targetSpeedMph = math.floor(targetSpeedMps * MPS_TO_MPH + 0.5)
end

chaos.effect{
    name = "Need for Speed",
    category = "Vehicles",
    type = "long",
    desc = "Keep your vehicle at top speed, or else...",
    start = function()
        timerLeft = MAX_TIMER_SEC
        lastVeh = nil
        lastShownSec = 10
        explodedThisVeh = false
        engineArmed = false
        seatHoldSec = 0.0
    end,
    tick = function(dt)
        local me = chaos.player()
        if not me:exists() then return end

        local step = dt or 0.016
        local veh = chaos.vehicle()

        -- If the player was in an armed vehicle and exited it, detonate immediately
        if lastVeh and lastVeh:exists() and (not veh or veh ~= lastVeh) then
            if engineArmed and not explodedThisVeh and VEHICLE.IS_VEHICLE_DRIVEABLE(lastVeh, false, false) then
                explodedThisVeh = true
                VEHICLE.EXPLODE_VEHICLE(lastVeh, true, false, nil)
            end
            lastVeh = nil
            explodedThisVeh = false
            engineArmed = false
            seatHoldSec = 0.0
        end

        if not veh or not veh:exists() or not VEHICLE.IS_VEHICLE_DRIVEABLE(veh, false, false) then
            lastVeh = nil
            explodedThisVeh = false
            engineArmed = false
            seatHoldSec = 0.0
            return
        end

        if veh ~= lastVeh then
            lastVeh = veh
            timerLeft = MAX_TIMER_SEC
            lastShownSec = 10
            explodedThisVeh = false
            engineArmed = false
            seatHoldSec = 0.0
            computeVehicleThreshold(veh)
        end

        if explodedThisVeh then return end

        -- Arm only once seated inside the vehicle and either the car moves or the ignition sequence completes
        if not engineArmed then
            if PED.IS_PED_SITTING_IN_VEHICLE(me, veh) and VEHICLE.GET_VEHICLE_ENGINE_HEALTH(veh) > 0.0 then
                seatHoldSec = seatHoldSec + step
                if ENTITY.GET_ENTITY_SPEED(veh) > 0.5 or seatHoldSec >= 1.2 then
                    engineArmed = true
                    timerLeft = MAX_TIMER_SEC
                    lastShownSec = 10
                    chaos.notify("Bomb Armed, Target Speed: " .. targetSpeedMph .. " MPH ")
                end
            else
                seatHoldSec = 0.0
            end
            return
        end

        local speed = ENTITY.GET_ENTITY_SPEED(veh)

        if speed >= targetSpeedMps then
            if MAX_TIMER_SEC > timerLeft then
                timerLeft = math.min(MAX_TIMER_SEC, timerLeft + RECOVERY_RATE * step)
                local curSec = math.ceil(timerLeft)
                if curSec > lastShownSec then
                    lastShownSec = curSec
                    if curSec == 10 then
                        chaos.notify("Bomb timer fully recovered (10s)!")
                    else
                        chaos.notify("Recovering timer: " .. curSec .. "s")
                    end
                end
            end
        else
            timerLeft = math.max(0.0, timerLeft - step)
            local curSec = math.ceil(timerLeft)
            if lastShownSec > curSec and curSec > 0 then
                lastShownSec = curSec
                chaos.notify("Below " .. targetSpeedMph .. " MPH! Detonating in " .. curSec .. "s...")
            end

            if 0.0 >= timerLeft then
                explodedThisVeh = true
                VEHICLE.EXPLODE_VEHICLE(veh, true, false, nil)
                chaos.notify("Dropped below " .. targetSpeedMph .. " MPH!")
            end
        end
    end,
    stop = function()
        lastVeh = nil
        explodedThisVeh = false
        engineArmed = false
        seatHoldSec = 0.0
    end,
}
