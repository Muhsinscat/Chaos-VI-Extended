chaos.effect{
    name = "Spawn Bale Trailer",
    category = "Vehicles",
    type = "instant",
    desc = "Spawns a Bale Trailer on your exact position.",
    start = function()
        local me = chaos.player()
        if not me:exists() then return end

        chaos.run(function()
            local pos = chaos.coords(me)
            local heading = ENTITY.GET_ENTITY_HEADING(me)

            local veh = chaos.spawnVehicle("baletrailer", pos, heading)
            if veh and veh:exists() then
                VEHICLE.SET_VEHICLE_ON_GROUND_PROPERLY(veh, false, 0, false)
            end
        end)
    end,
}
