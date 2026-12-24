-- Keeps your special ability / focus meter full every frame while active.
chaos.effect{
    name = "Infinite Focus",
    category = "Player",
    type = "long",                 -- change to "short" if you want a shorter duration
    desc = "Your special ability / focus never runs out while active.",
    tick = function()
        local me = chaos.player()
        if not me:exists() then return end

        -- Charge and refill special ability / focus meter every frame (verified in natives.h)
        PLAYER.VI_CHARGE_SPECIAL_ABILITY(me, 0, 100.0, true, false)
        PLAYER.VI_FILL_PLAYER_SPECIAL_ABILITY_PART(me, 0, 100)
    end,
}
