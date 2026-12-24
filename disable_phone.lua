-- Blocks opening your mobile phone while active (if already up, lets you put it away normally).
local phoneOpenInputs = {
    chaos.joaat("INPUT_PHONE"),
    chaos.joaat("INPUT_CELLPHONE_UP"),
    chaos.joaat("INPUT_OPEN_PHONE"),
}

chaos.effect{
    name = "Disable Phone",
    category = "Player",
    type = "long",
    desc = "Seems like your phone battery died, shouldve recharged it.",
    tick = function()
        local me = chaos.player()
        if not me:exists() then return end

        -- If the phone was already up when the effect started, don't interfere so you can exit normally
        if PED.IS_PED_RUNNING_MOBILE_PHONE_TASK(me, false) then
            return
        end

        -- Block phone-open inputs every frame
        for _, h in ipairs(phoneOpenInputs) do
            PAD.DISABLE_CONTROL_ACTION(0, h, true)
        end
    end,
}
