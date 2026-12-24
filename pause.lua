-- Opens the in-game pause menu cleanly without freezing the engine loop.
chaos.effect{
    name = "Pause",
    category = "Player",
    type = "instant",
    desc = "Opens the pause menu right in the middle of what you're doing.",
    start = function()
        PAD.SET_CONTROL_VALUE_NEXT_FRAME(0, chaos.joaat("INPUT_FRONTEND_PAUSE"), 1.0)
        PAD.SET_CONTROL_VALUE_NEXT_FRAME(0, chaos.joaat("INPUT_FRONTEND_PAUSE_ALTERNATE"), 1.0)
    end,
}
