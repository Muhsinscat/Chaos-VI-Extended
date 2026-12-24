-- Port of GTA V Chaos Mod's "Innocence Is Illegal":
-- Adds +1 wanted star every 4 seconds while innocent; committing ANY crime (hurting/killing someone,
-- shooting, or triggering a natural wanted increase) immediately clears your wanted level for 8 seconds!
local SAFE_WINDOW_SEC = 8.0
local STAR_TICK_SEC = 4.0

local safeUntil = 0
local nextStarTick = 0
local trackedPeds = {}
local nextScan = 0
local expectedStars = 0

local function commitCrime(me, now)
    safeUntil = now + SAFE_WINDOW_SEC
    nextStarTick = safeUntil
    expectedStars = 0
    if PLAYER.GET_PLAYER_WANTED_LEVEL(me) > 0 then
        PLAYER.CLEAR_PLAYER_WANTED_LEVEL(me)
    end
    chaos.notify("Crime committed! Wanted level cleared for 8s.")
end

chaos.effect{
    name = "Innocence Is Illegal",
    category = "Player",
    type = "short",
    desc = "Being innocent adds +1 wanted star repeatedly—commit any crime to clear your stars!",
    start = function()
        local now = chaos.now()
        safeUntil = now + 2.0
        nextStarTick = safeUntil
        trackedPeds = {}
        nextScan = 0
        expectedStars = 0

        local me = chaos.player()
        if me:exists() then
            PLAYER.CLEAR_PLAYER_WANTED_LEVEL(me)
        end
        chaos.notify("Innocence Is Illegal: Commit a crime or gain +1 star every 4s!")
    end,
    tick = function()
        local me = chaos.player()
        if not me:exists() then return end

        local now = chaos.now()
        local curStars = PLAYER.GET_PLAYER_WANTED_LEVEL(me)

        -- 1. If the game itself raised your wanted level (shooting, carjacking, assault, explosion), you committed a crime!
        if curStars > expectedStars then
            commitCrime(me, now)
            return
        end

        -- 2. Shooting or melee combat also counts immediately as committing a crime
        if PED.IS_PED_SHOOTING(me) or PED.IS_PED_IN_MELEE_COMBAT(me) then
            if now >= safeUntil - (SAFE_WINDOW_SEC - 1.0) then
                commitCrime(me, now)
                return
            end
        end

        -- 3. Any nearby ped dying while you're in the area also clears your wanted level
        if now >= nextScan then
            nextScan = now + 0.25
            for _, ped in ipairs(chaos.pedsWide(100, 50)) do
                if ped and ped:exists() and ped ~= me and not PED.IS_PED_A_PLAYER(ped) then
                    local key = tostring(ped)
                    local isDead = PED.IS_PED_DEAD_OR_DYING(ped, true)

                    if isDead and trackedPeds[key] == false then
                        trackedPeds[key] = true
                        commitCrime(me, now)
                        return
                    elseif not isDead and trackedPeds[key] == nil then
                        trackedPeds[key] = false
                    end
                end
            end
        end

        -- 4. Add +1 star every 4s while innocent, or keep wanted level at 0 during the 8s post-crime window
        if now >= safeUntil then
            if now >= nextStarTick then
                nextStarTick = now + STAR_TICK_SEC
                local target = math.min(5, curStars + 1)
                if target > curStars then
                    expectedStars = target
                    PLAYER.VI_RAISE_PLAYER_WANTED_LEVEL(me, target)
                    chaos.notify("Innocence Is Illegal: +1 Wanted Star (" .. target .. "★)")
                end
            end
        else
            expectedStars = 0
            if curStars > 0 then
                PLAYER.CLEAR_PLAYER_WANTED_LEVEL(me)
            end
        end
    end,
    stop = function()
        trackedPeds = {}
        expectedStars = 0
        local me = chaos.player()
        if me:exists() then
            PLAYER.CLEAR_PLAYER_WANTED_LEVEL(me)
        end
    end,
}
