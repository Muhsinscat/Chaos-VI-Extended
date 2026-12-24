-- Draws two solid black bars on the left and right sides of the screen.
local BAR_WIDTH = 0.34

chaos.effect{
    name = "Portrait",
    category = "Camera",
    type = "short",
    desc = "Adds two black bars to the left and right sides of your screen.",
    tick = function()
        GRAPHICS.SET_SCRIPT_GFX_DRAW_ORDER(0)
        GRAPHICS._0x453A5B27FB788D81()

        -- Left black bar
        GRAPHICS.DRAW_BINK_MOVIE(0, BAR_WIDTH * 0.5, 0.5, BAR_WIDTH, 1.0, 0.0, 0, 0, 0, 255)
        -- Right black bar
        GRAPHICS.DRAW_BINK_MOVIE(0, 1.0 - (BAR_WIDTH * 0.5), 0.5, BAR_WIDTH, 1.0, 0.0, 0, 0, 0, 255)
    end,
}
