-- Port of GTA V Chaos Mod's "Eternal Screams":
-- Forces your character and every nearby pedestrian to scream nonstop while active.
local nextScreamTick = 0

local function makePedScream(ped)
    if not ped or not ped:exists() or PED.IS_PED_DEAD_OR_DYING(ped, true) then return end

    -- Enable screaming/pain audio and trigger pain/scream vocalization (7 = death/terror scream, 8 = on-fire scream)
    AUDIO.DISABLE_PED_PAIN_AUDIO(ped, false)
    AUDIO.PLAY_PAIN(ped, 8, 1.0, false, 0)
    AUDIO.PLAY_PAIN(ped, 7, 1.0, false, 0)
end

chaos.effect{
    name = "Eternal Screams",
    category = "Audio",
    type = "long",
    desc = "Everyone around you—and you—scream in pure terror nonstop.",
    start = function()
        nextScreamTick = 0
        local me = chaos.player()
        if me:exists() then
            makePedScream(me)
        end
    end,
    tick = function()
        local now = chaos.now()
        if now < nextScreamTick then return end
        nextScreamTick = now + 0.65

        local me = chaos.player()
        if me:exists() then
            makePedScream(me)
        end

        for _, p in ipairs(chaos.pedsWide(100, 50)) do
            if p and p:exists() and p ~= me and not PED.IS_PED_DEAD_OR_DYING(p, true) then
                makePedScream(p)
            end
        end
    end,
    stop = function()
        local me = chaos.player()
        if me:exists() then
            AUDIO.STOP_PED_SPEAKING(me, true)
        end
        for _, p in ipairs(chaos.pedsWide(120, 60)) do
            if p and p:exists() then
                AUDIO.STOP_PED_SPEAKING(p, true)
            end
        end
    end,
}
