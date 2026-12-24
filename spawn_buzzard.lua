chaos.effect{
    name = "Spawn Buzzard",
    category = "Vehicles",
    type = "instant",
    desc = "A Buzzard attack helicopter spawns right in front of you.",
    start = function()
        local me = chaos.player()
        if not me:exists() then return end

        chaos.run(function()
            local pos = chaos.coords(me)
            local heading = ENTITY.GET_ENTITY_HEADING(me)
            local rad = math.rad(heading)

            -- Place 8 m ahead of where you're facing so the rotor blades clear your character
            local x = pos.x - math.sin(rad) * 8.0
            local y = pos.y + math.cos(rad) * 8.0
            local gz = chaos.groundZ(chaos.vec(x, y, pos.z + 5.0))
            local z = gz and (gz + 1.2) or (pos.z + 0.5)

            local heli = chaos.spawnVehicle("buzzard", chaos.vec(x, y, z), heading)
            if heli and heli:exists() then
                VEHICLE.SET_VEHICLE_ON_GROUND_PROPERLY(heli, true, 0, true)
                VEHICLE.SET_VEHICLE_DOORS_LOCKED(heli, 1)
                VEHICLE.SET_VEHICLE_ENGINE_ON(heli, true, true, false)

                -- Remove any radar blip/tracker and release mission-entity tracking on the Buzzard
                local blip = HUD.GET_BLIP_FROM_ENTITY(heli)
                if blip and HUD.DOES_BLIP_EXIST(blip) then
                    HUD.REMOVE_BLIP(blip)
                end
                ENTITY.SET_VEHICLE_AS_NO_LONGER_NEEDED(heli)

                chaos.notify("Buzzard delivered!")
            else
                chaos.notify("Failed to spawn Buzzard")
                chaos.log("Spawn Buzzard: model 'buzzard' failed to spawn")
            end
        end)
    end,
}
