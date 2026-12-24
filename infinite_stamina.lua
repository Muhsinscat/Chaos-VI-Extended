-- Resets player ped stamina every frame while active.
chaos.effect{
    name = "Infinite Stamina",
    category = "Player",
    type = "long",
    desc = "Your stamina never runs out: sprint, swim, and climb forever.",
    tick = function()
        local me = chaos.player()
        if not me:exists() then return end
        PED._RESET_PED_STAMINA(me)
    end,
}
