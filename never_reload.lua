-- Keeps your weapon clip full so you never have to reload while active.
chaos.effect{
    name = "Never Reload",
    category = "Player",
    type = "short",
    desc = "Your weapon magazine never empties while active.",
    start = function()
        local me = chaos.player()
        if not me:exists() then return end
        WEAPON.SET_PED_INFINITE_AMMO_CLIP(me, true)
    end,
    tick = function()
        local me = chaos.player()
        if not me:exists() then return end
        WEAPON.SET_PED_INFINITE_AMMO_CLIP(me, true)
        WEAPON._REFILL_AMMO_IN_CURRENT_PED_WEAPON(me)
    end,
    stop = function()
        local me = chaos.player()
        if not me:exists() then return end
        WEAPON.SET_PED_INFINITE_AMMO_CLIP(me, false)
    end,
}
