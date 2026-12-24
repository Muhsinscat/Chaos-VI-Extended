-- Slows down the game speed to 0.2x while active, then restores normal 1.0x speed on stop.
chaos.effect{
    name = "0.2x Game Speed",
    category = "World",
    type = "short",
    desc = "Slows time down to 0.2x speed.",
    start = function()
        MISC.SET_TIME_SCALE(0.2)
    end,
    tick = function()
        MISC.SET_TIME_SCALE(0.2)
    end,
    stop = function()
        MISC.SET_TIME_SCALE(1.0)
    end,
}
