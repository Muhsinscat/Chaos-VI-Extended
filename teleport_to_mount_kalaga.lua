-- Teleports the player (and their vehicle) to Mount Kalaga.
chaos.effect{
    name = "Teleport to Mount Kalaga",
    category = "Teleport",
    type = "instant",
    desc = "Teleports you and your vehicle straight to the peak of Mount Kalaga.",
    usable = function()
        return chaos.canTeleport()
    end,
    start = function()
        chaos.teleport(
            chaos.vec(-3430.3, 6370.5, 403.6),
            {name = "Mount Kalaga", mode = "ground"}
        )
    end,
}
