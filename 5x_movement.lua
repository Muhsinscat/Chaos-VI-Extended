local FORCE_MULT = 28.0

chaos.effect{
    name = "5x Movement",
    category = "Player",
    type = "short",
    desc = "You walk, run, and sprint 5 times faster.",
    tick = function()
        local me = chaos.player()
        if not me:exists() then return end

        PED.SET_PED_MOVE_RATE_OVERRIDE(me, 5.0)
        PED.SET_PED_MAX_MOVE_BLEND_RATIO(me, 5.0)

        if not PED.IS_PED_ON_FOOT(me) or PED.IS_PED_RAGDOLL(me) or PED.IS_PED_FALLING(me) or PED.IS_PED_JUMPING(me) then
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
            ENTITY.APPLY_FORCE_TO_ENTITY_CENTER_OF_MASS(me, 1, chaos.vec(fwd.x * f, fwd.y * f, 0.0), false, false, true, true)
        end
    end,
    stop = function()
        local me = chaos.player()
        if me:exists() then
            PED.SET_PED_MOVE_RATE_OVERRIDE(me, 1.0)
            PED.SET_PED_MAX_MOVE_BLEND_RATIO(me, 3.0)
        end
    end,
}
