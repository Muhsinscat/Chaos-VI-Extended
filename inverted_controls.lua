-- Inverts on-foot movement and vehicle driving without launching while aiming, jumping, or idling.
local REVERSE_FORCE_PED = -11.5
local MAX_PED_SPEED = 6.5
local MAX_VEH_SPEED = 14.0

local VEH_GAS = chaos.joaat("INPUT_VEH_ACCELERATE")
local VEH_BRAKE = chaos.joaat("INPUT_VEH_BRAKE")

chaos.effect{
    name = "Invert Controls",
    category = "Player",
    type = "short",
    desc = "Your movement and driving controls push you in the opposite direction.",
    tick = function()
        local me = chaos.player()
        if not me:exists() then return end

        -- 1. On-Foot Movement: ONLY apply reverse force when grounded, not aiming/strafing, and under speed cap
        local pid = PLAYER.GET_PLAYER_INDEX()
        local aiming = PLAYER.IS_PLAYER_FREE_AIMING(pid) or CAM.IS_AIM_CAM_ACTIVE()

        if PED.IS_PED_ON_FOOT(me)
            and not aiming
            and not TASK.IS_PED_STRAFING(me)
            and not PED.IS_PED_RAGDOLL(me)
            and not PED.IS_PED_FALLING(me)
            and not PED.IS_PED_JUMPING(me)
            and not ENTITY.IS_ENTITY_IN_AIR(me)
            and ENTITY.GET_ENTITY_SPEED(me) < MAX_PED_SPEED then

            local scale = 0.0
            if TASK.IS_PED_SPRINTING(me) then
                scale = 1.0
            elseif TASK.IS_PED_RUNNING(me) then
                scale = 0.72
            elseif TASK.IS_PED_WALKING(me) then
                scale = 0.4
            end

            if scale > 0.0 then
                local fwd = ENTITY.GET_ENTITY_FORWARD_VECTOR(me)
                local f = REVERSE_FORCE_PED * scale
                ENTITY.APPLY_FORCE_TO_ENTITY_CENTER_OF_MASS(
                    me, 1,
                    chaos.vec(fwd.x * f, fwd.y * f, 0.0),
                    false, false, true, true
                )
            end
        end

        -- 2. Vehicle Driving: ONLY push when holding Accelerate (goes backward) or Brake (goes forward)
        local veh = chaos.vehicle()
        if veh and veh:exists() and VEHICLE.IS_VEHICLE_ON_ALL_WHEELS(veh) then
            local gasHeld = PAD.IS_CONTROL_PRESSED(0, VEH_GAS) or PAD.GET_CONTROL_UNBOUND_NORMAL(0, VEH_GAS) > 0.1
            local brakeHeld = PAD.IS_CONTROL_PRESSED(0, VEH_BRAKE) or PAD.GET_CONTROL_UNBOUND_NORMAL(0, VEH_BRAKE) > 0.1
            local speed = ENTITY.GET_ENTITY_SPEED(veh)

            if gasHeld and speed < MAX_VEH_SPEED then
                local fwd = ENTITY.GET_ENTITY_FORWARD_VECTOR(veh)
                ENTITY.APPLY_FORCE_TO_ENTITY_CENTER_OF_MASS(
                    veh, 1,
                    chaos.vec(-fwd.x * 16.0, -fwd.y * 16.0, 0.0),
                    false, false, true, true
                )
            elseif brakeHeld and speed < MAX_VEH_SPEED then
                local fwd = ENTITY.GET_ENTITY_FORWARD_VECTOR(veh)
                ENTITY.APPLY_FORCE_TO_ENTITY_CENTER_OF_MASS(
                    veh, 1,
                    chaos.vec(fwd.x * 16.0, fwd.y * 16.0, 0.0),
                    false, false, true, true
                )
            end
        end
    end,
}
