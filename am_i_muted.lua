-- Mutes all ambient and scripted dialogue for the player and nearby peds while active,
-- then restores normal speech on stop.
local mutedPeds = {}
local nextScan = 0

local function mutePed(ped)
    if not ped or not ped:exists() then return end

    local key = tostring(ped)
    mutedPeds[key] = ped

    AUDIO.SET_IS_SCRIPTED_SPEECH_DISABLED(ped, true)
    if AUDIO.IS_ANY_SPEECH_PLAYING(ped) then
        AUDIO.STOP_PED_SPEAKING(ped, true)
        AUDIO.STOP_CURRENT_PLAYING_SPEECH(ped, 0)
        AUDIO.STOP_CURRENT_PLAYING_AMBIENT_SPEECH(ped, 0)
    end
end

chaos.effect{
    name = "Am I Muted?",
    category = "Audio",
    type = "long",
    desc = "Everyone loses their voice—all character dialogue and ambient speech are muted.",
    start = function()
        mutedPeds = {}
        nextScan = 0

        local me = chaos.player()
        if me:exists() then
            mutePed(me)
        end
    end,
    tick = function()
        local me = chaos.player()
        if me:exists() then
            mutePed(me)
        end

        local now = chaos.now()
        if now >= nextScan then
            nextScan = now + 0.35
            for _, p in ipairs(chaos.pedsWide(120, 60)) do
                if p and p:exists() and not PED.IS_PED_DEAD_OR_DYING(p, true) then
                    mutePed(p)
                end
            end
        end

        -- Interrupt any active ambient or scripted speech immediately
        for _, ped in pairs(mutedPeds) do
            if ped and ped:exists() and AUDIO.IS_ANY_SPEECH_PLAYING(ped) then
                AUDIO.STOP_PED_SPEAKING(ped, true)
                AUDIO.STOP_CURRENT_PLAYING_SPEECH(ped, 0)
                AUDIO.STOP_CURRENT_PLAYING_AMBIENT_SPEECH(ped, 0)
            end
        end
    end,
    stop = function()
        for _, ped in pairs(mutedPeds) do
            if ped and ped:exists() then
                AUDIO.SET_IS_SCRIPTED_SPEECH_DISABLED(ped, false)
            end
        end
        mutedPeds = {}
    end,
}
