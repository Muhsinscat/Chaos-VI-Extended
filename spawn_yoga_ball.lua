chaos.effect{
    name = "Spawn Yoga Ball",
    category = "World",
    type = "instant",
    desc = "Spawns a giant inflatable Swiss ball on your exact position.",
    start = function()
        local me = chaos.player()
        if not me:exists() then return end

        chaos.run(function()
            local pos = chaos.coords(me)
            local heading = ENTITY.GET_ENTITY_HEADING(me)

            local obj = chaos.spawnObject("prop_am_swissball_01a", pos)
            if obj and obj:exists() then
                ENTITY.SET_ENTITY_HEADING(obj, heading)
                OBJECT.PLACE_OBJECT_ON_GROUND_PROPERLY(obj, false, false)
                PHYSICS.ACTIVATE_PHYSICS(obj)
            end
        end)
    end,
}
