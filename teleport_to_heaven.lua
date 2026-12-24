-- Teleports the player (and their vehicle) 1,000 meters up into the sky ("Heaven").
chaos.effect{
    name = "Teleport to Heaven",
    category = "Teleport",
    type = "instant",
    desc = "Teleports you and your vehicle 1,000 meters into the sky. Hope you have a parachute!",
    usable = function()
        return chaos.canTeleport()
    end,
    start = function()
        chaos.teleport(
            chaos.vec(-1883.3, 4645.9, 1000.0),
            {name = "Heaven", mode = "exact"}
        )
    end,
}
