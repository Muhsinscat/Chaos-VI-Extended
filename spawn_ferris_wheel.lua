chaos.effect{
    name = "Spawn Windpump Wheel Tower",
    category = "World",
    type = "instant",
    desc = "Spawns a giant windpump wheel tower on your exact position.",
    start = function()
        local me = chaos.player()
        if not me:exists() then return end

        chaos.run(function()
            local pos = chaos.coords(me)
            local heading = ENTITY.GET_ENTITY_HEADING(me)

            local obj = chaos.spawnObject("prop_am_windpump_01a", pos)
            if obj and obj:exists() then
                ENTITY.SET_ENTITY_HEADING(obj, heading)
                OBJECT.PLACE_OBJECT_ON_GROUND_PROPERLY(obj, false, false)
                ENTITY.FREEZE_ENTITY_POSITION(obj, true)
            end
        end)
    end,
}
