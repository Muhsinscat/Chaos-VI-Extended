chaos.effect{
    name = "Disassemble Current Vehicle",
    category = "Vehicles",
    type = "instant",
    desc = "Every door, window, and tire falls off your vehicle.",
    start = function()
        local veh = chaos.vehicle()
        if not veh or not veh:exists() then
            chaos.notify("Not in a vehicle!")
            return
        end

        VEHICLE.SET_VEHICLE_CAN_BREAK(veh, true)

        -- Break off all doors (0-5)
        for door = 0, 5 do
            VEHICLE.SET_DOOR_ALLOWED_TO_BE_BROKEN_OFF(veh, door, true)
            VEHICLE.SET_VEHICLE_DOOR_BROKEN(veh, door, false)
        end

        -- Remove all windows (0-7)
        for win = 0, 7 do
            VEHICLE.REMOVE_VEHICLE_WINDOW(veh, win)
        end

        -- Burst all tires (0-5)
        VEHICLE.SET_VEHICLE_TYRES_CAN_BURST(veh, true)
        for wheel = 0, 5 do
            VEHICLE.SET_VEHICLE_TYRE_BURST(veh, wheel, true, 1000.0)
        end

        chaos.notify("Some assembly required!")
    end,
}
