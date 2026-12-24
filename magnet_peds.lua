-- Immediately pulls every loaded ped across the entire map toward you while granting God Mode.
local MAX_SCAN_RADIUS = 10000.0
local MAX_PEDS = 250
local PULL_SPEED = 32.0
local tracked = {}

local function grabAndPull(p, me, mine, myPos)
    if p == me or not p:exists() then return end
    if mine and PED.IS_PED_IN_VEHICLE(p, mine, false, false, false) then return end

    local key = tostring(p)
    if not tracked[key] then
        tracked[key] = p
        if PED.IS_PED_IN_ANY_VEHICLE(p, false, false, false) then
            TASK.CLEAR_PED_TASKS_IMMEDIATELY(p, false, false)
        end
        ENTITY.SET_ENTITY_HAS_GRAVITY(p, false)
        PED.SET_PED_CAN_RAGDOLL(p, true)
        chaos.throw(p, chaos.vec(0.0, 0.0, 0.2))
    elseif PED.IS_PED_IN_ANY_VEHICLE(p, false, false, false) then
        TASK.CLEAR_PED_TASKS_IMMEDIATELY(p, false, false)
    end

    local pPos = chaos.coords(p)
    local dx = myPos.x - pPos.x
    local dy = myPos.y - pPos.y
    local dz = (myPos.z + 1.0) - pPos.z
    local dist = math.sqrt(dx * dx + dy * dy + dz * dz)

    if dist > 1.8 then
        ENTITY.SET_ENTITY_VELOCITY(p, chaos.vec(
            (dx / dist) * PULL_SPEED,
            (dy / dist) * PULL_SPEED,
            (dz / dist) * PULL_SPEED
        ))
    end
end

chaos.effect{
    name = "Ped Magnet",
    category = "Peds",
    type = "short",
    conflict = "god mode",
    desc = "Every single loaded ped in the world immediately flies toward you while you are invincible.",
    start = function()
        tracked = {}
        chaos.godMode(true)

        -- Immediately grab and pull every loaded ped on frame 0 without waiting for the first tick
        local me = chaos.player()
        if me:exists() then
            local myPos = chaos.coords(me)
            local mine = chaos.vehicle()
            for _, p in ipairs(chaos.pedsWide(MAX_SCAN_RADIUS, MAX_PEDS)) do
                grabAndPull(p, me, mine, myPos)
            end
        end
    end,
    tick = function()
        local me = chaos.player()
        if not me:exists() then return end

        local myPos = chaos.coords(me)
        local mine = chaos.vehicle()

        -- Scan and pull every frame so newly streamed peds are grabbed the instant they appear
        for _, p in ipairs(chaos.pedsWide(MAX_SCAN_RADIUS, MAX_PEDS)) do
            grabAndPull(p, me, mine, myPos)
        end

        for key, p in pairs(tracked) do
            if not p or not p:exists() then
                tracked[key] = nil
            end
        end
    end,
    stop = function()
        chaos.godMode(false)
        for _, p in pairs(tracked) do
            if p and p:exists() then
                ENTITY.SET_ENTITY_HAS_GRAVITY(p, true)
            end
        end
        tracked = {}
    end,
}
