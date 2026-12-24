-- Instant effect: sets the leads relationship value (Jason & Lucia) to 4/4 (100 out of 100).
chaos.effect{
    name = "Madly In Love",
    category = "Player",
    type = "instant",
    desc = "Sets Jason and Lucia's relationship meter to 4/4 (maximum).",
    start = function()
        PLAYER.VI_SET_LEADS_RELATIONSHIP_VALUE(100, 0)
    end,
}
