-- A template to copy. "short" uses the menu's Short Effect Time.
local FORCE_MULT = 28.0
local JUMP_BOOST = 14.0
local wasJumping = false

chaos.effect{
    name = "Super Run & Super Jump",
    category = "Player",
    type = "short",
    desc = "You move 5 times faster and jump high into the air.",
    start = function()
        wasJumping = false
    end,
    tick = function()
        local me = chaos.player()
        if not me:exists() then return end

        PED.SET_PED_MOVE_RATE_OVERRIDE(me, 5.0)
        PED.SET_PED_MAX_MOVE_BLEND_RATIO(me, 5.0)
        PED.SET_PED_CAN_RAGDOLL_FROM_PLAYER_IMPACT(me, false)

        if not PED.IS_PED_ON_FOOT(me) or PED.IS_PED_RAGDOLL(me) then
            wasJumping = false
            return
        end

        -- 1. Super Jump: apply a single upward impulse the moment a jump starts
        local jumping = PED.IS_PED_JUMPING(me)
        if jumping and not wasJumping then
            local fwd = ENTITY.GET_ENTITY_FORWARD_VECTOR(me)
            ENTITY.APPLY_FORCE_TO_ENTITY_CENTER_OF_MASS(
                me, 1,
                chaos.vec(fwd.x * 4.0, fwd.y * 4.0, JUMP_BOOST),
                false, false, true, true
            )
        end
        wasJumping = jumping

        -- 2. 5x Ground Speed (only while grounded and not falling/jumping)
        if jumping or PED.IS_PED_FALLING(me) then
            return
        end

        local scale = 0.0
        if TASK.IS_PED_SPRINTING(me) then
            scale = 1.0
        elseif TASK.IS_PED_RUNNING(me) then
            scale = 0.65
        elseif TASK.IS_PED_WALKING(me) then
            scale = 0.25
        end

        if scale > 0.0 then
            local fwd = ENTITY.GET_ENTITY_FORWARD_VECTOR(me)
            local f = FORCE_MULT * scale
            ENTITY.APPLY_FORCE_TO_ENTITY_CENTER_OF_MASS(
                me, 1,
                chaos.vec(fwd.x * f, fwd.y * f, 0.0),
                false, false, true, true
            )
        end
    end,
    stop = function()
        wasJumping = false
        local me = chaos.player()
        if me:exists() then
            PED.SET_PED_MOVE_RATE_OVERRIDE(me, 1.0)
            PED.SET_PED_MAX_MOVE_BLEND_RATIO(me, 3.0)
            PED.SET_PED_CAN_RAGDOLL_FROM_PLAYER_IMPACT(me, true)
        end
    end,
}
