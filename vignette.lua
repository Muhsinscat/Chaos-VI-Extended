chaos.effect{
    name = "Vignette",
    category = "Camera",
    type = "long",
    conflict = "screen filter",
    desc = "Switches your vision to heat-seeking thermal imaging.",
    start = function()
        GRAPHICS._0xE2FA57BA011ABD92(true)
        GRAPHICS._0xC9A1158E603136A2(true)
    end,
    tick = function()
        if not GRAPHICS.GET_USINGSEETHROUGH() then
            GRAPHICS._0xE2FA57BA011ABD92(true)
        end
    end,
    stop = function()
        GRAPHICS._0xE2FA57BA011ABD92(false)
        GRAPHICS._0xC9A1158E603136A2(false)
    end,
}
