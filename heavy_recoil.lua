local INPUT_ATTACK = 24
local INPUT_VEH_ATTACK = 68
local lastKick = 0

chaos.effect{
    name = "Heavy Recoil",
    category = "Player",
    type = "long",
    desc = "Your guns kick like a cannon every time you pull the trigger.",
    start = function()
        lastKick = 0
    end,
    tick = function()
        local me = chaos.player()
        if not me:exists() then return end

        local firing = PED.IS_PED_SHOOTING(me)
            or (WEAPON.IS_PED_ARMED(me, 4) and (PAD.IS_CONTROL_PRESSED(0, INPUT_ATTACK) or PAD.IS_CONTROL_PRESSED(0, INPUT_VEH_ATTACK)))

        if firing and (chaos.now() - lastKick >= 0.08) then
            lastKick = chaos.now()
            local who = chaos.mover()
            if who and who:exists() then
                local fwd = ENTITY.GET_ENTITY_FORWARD_VECTOR(who)
                ENTITY.APPLY_FORCE_TO_ENTITY_CENTER_OF_MASS(
                    who, 1,
                    chaos.vec(-fwd.x * 18.0, -fwd.y * 18.0, 4.5),
                    false, false, true, true
                )
            end
        end
    end,
}
