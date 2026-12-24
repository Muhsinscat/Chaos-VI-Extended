-- Teleports you (and your vehicle) to your current safehouse.
local safehouses = {
    [0x072B3FF4] = {name = "Jason's House", x = -2321.10, y = -5528.72, z = 11.61, heading = 0.0},
    default = {name = "Jason's House", x = -2321.10, y = -5528.72, z = 11.61, heading = 0.0},
}

chaos.effect{
    name = "Teleport to Jason's House",
    category = "Teleport",
    type = "instant",
    desc = "Teleports you and your vehicle straight back to Jason's House.",
    usable = function()
        return chaos.canTeleport()
    end,
    start = function()
        local me = chaos.player()
        if not me:exists() then return end

        local charHash = PLAYER.VI_GET_PLAYER_CHARACTER_HASH(0)
        local dest = safehouses[charHash] or safehouses.default

        chaos.teleport(
            chaos.vec(dest.x, dest.y, dest.z),
            {heading = math.rad(dest.heading or 0.0), name = dest.name, mode = "ground"}
        )
    end,
}
