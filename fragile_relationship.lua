-- Instant effect: sets the leads relationship value (Jason & Lucia) to 1/4 (25 out of 100).
chaos.effect{
    name = "Fragile Relationship",
    category = "Player",
    type = "instant",
    desc = "Sets Jason and Lucia's relationship meter to 1/4.",
    start = function()
        PLAYER.VI_SET_LEADS_RELATIONSHIP_VALUE(25, 0)
    end,
}
