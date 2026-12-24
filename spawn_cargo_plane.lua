local PLANES = { "jet", "jet2" }

chaos.effect{
    name = "Spawn Cargo Plane",
    category = "Vehicles",
    type = "instant",
    desc = "Spawns a massive passenger jet on your exact position.",
    start = function()
        local me = chaos.player()
        if not me:exists() then return end

        chaos.run(function()
            local pos = chaos.coords(me)
            local heading = ENTITY.GET_ENTITY_HEADING(me)

            local model = PLANES[math.random(#PLANES)]
            local veh = chaos.spawnVehicle(model, pos, heading)
            if veh and veh:exists() then
                VEHICLE.SET_VEHICLE_ON_GROUND_PROPERLY(veh, false, 0, false)

                -- Remove any radar blip/tracker attached to the spawned plane
                local blip = HUD.GET_BLIP_FROM_ENTITY(veh, 0)
                if blip and HUD.DOES_BLIP_EXIST(blip) then
                    HUD.REMOVE_BLIP(blip)
                end
            end
        end)
    end,
}
