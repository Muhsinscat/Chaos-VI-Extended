-- Port of GTA V Chaos Mod's "Rocket Man":
-- Launches the player skyward with spaced-out ignition bursts that start slow and ramp up fast!
local LAUNCH_DURATION_SEC = 3.8
local START_INTERVAL_SEC = 0.42     -- slow, spaced-out ignition bursts at the start
local END_INTERVAL_SEC = 0.06       -- rapid, high-frequency rocket bursts at full thrust

chaos.effect{
    name = "Rocket Man",
    category = "Player",
    type = "instant",
    desc = "Blasts you into the sky with spaced-out rocket bursts that ramp up fast!",
    start = function()
        local me = chaos.player()
        if not me:exists() then return end

        chaos.run(function()
            local wasGod = chaos.godMode()
            chaos.godMode(true)
            ENTITY.SET_ENTITY_INVINCIBLE(me, true)

            -- Eject the player first if inside a vehicle
            if PED.IS_PED_IN_ANY_VEHICLE(me, false, false, false) then
                chaos.eject()
                chaos.wait(100)
            end

            if not me:exists() then
                if not wasGod then chaos.godMode(false) end
                return
            end

            -- Initial slow ignition pop into ragdoll
            local startPos = chaos.coords(me)
            FIRE.ADD_EXPLOSION(
                chaos.vec(startPos.x, startPos.y, startPos.z - 0.8),
                17,
                0.0,
                true,
                false,
                0.4,
                false
            )
            FIRE.START_ENTITY_FIRE(me)
            chaos.throw(me, chaos.vec(0.0, 0.0, 14.0))
            chaos.wait(math.floor(START_INTERVAL_SEC * 1000))

            -- Ramp burst frequency and upward thrust exponentially over LAUNCH_DURATION_SEC
            local startTime = chaos.now()
            local endTime = startTime + LAUNCH_DURATION_SEC

            while endTime > chaos.now() do
                if not me:exists() then break end

                local progress = math.min(1.0, (chaos.now() - startTime) / LAUNCH_DURATION_SEC)
                -- Quadratic ramp (progress^2) so bursts start slow and accelerate sharply near the end
                local ramp = progress * progress

                local interval = START_INTERVAL_SEC + (END_INTERVAL_SEC - START_INTERVAL_SEC) * ramp
                local upwardThrust = 9.0 + (18.0 * ramp)
                local shake = 0.2 + (0.6 * ramp)

                local pos = chaos.coords(me)
                chaos.push(me, 0.0, 0.0, upwardThrust)
                FIRE.ADD_EXPLOSION(
                    chaos.vec(pos.x, pos.y, pos.z - 1.1),
                    17,
                    0.0,
                    true,
                    false,
                    shake,
                    true
                )

                chaos.wait(math.max(40, math.floor(interval * 1000)))
            end

            -- Extinguish fire and keep fall protection active until landing safely
            if me:exists() then
                FIRE.STOP_ENTITY_FIRE(me)
            end

            local landDeadline = chaos.now() + 14.0
            while landDeadline > chaos.now() do
                if not me:exists() then break end
                if not ENTITY.IS_ENTITY_IN_AIR(me) then
                    chaos.wait(600)
                    break
                end
                chaos.wait(100)
            end

            if me:exists() then
                FIRE.STOP_ENTITY_FIRE(me)
                ENTITY.SET_ENTITY_INVINCIBLE(me, false)
            end
            if not wasGod then
                chaos.godMode(false)
            end
        end)
    end,
}
