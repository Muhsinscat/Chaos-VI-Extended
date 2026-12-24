local MAX_RANGE = 1000.0
local SCAN_RADIUS = 600.0
local INPUT_ATTACK = 24
local INPUT_VEH_ATTACK = 68
local lastShot = 0

local function hasGunEquipped(ped)
    local wep = WEAPON._GET_PED_CURRENT_HELD_WEAPON(ped)
    if not wep or wep == 0 or WEAPON.IS_WEAPON_MELEE_WEAPON(wep) then
        return false
    end
    return WEAPON.IS_WEAPON_A_GUN(wep) or WEAPON.IS_PED_ARMED(ped, 4)
end

local function camForward()
    local rot = CAM.GET_FINAL_RENDERED_CAM_ROT(2)
    local rx, rz = rot.x, rot.z
    if math.abs(rx) > 6.3 or math.abs(rz) > 6.3 or (rx == 0 and rz == 0) then
        rx, rz = math.rad(rx), math.rad(rz)
    end
    local cosP = math.cos(rx)
    return chaos.vec(-math.sin(rz) * cosP, math.cos(rz) * cosP, math.sin(rx))
end

local function launchTarget(e, fromPos)
    local at = chaos.coords(e)
    local dx, dy = at.x - fromPos.x, at.y - fromPos.y
    local dist = math.sqrt(dx * dx + dy * dy)
    if 0.1 > dist then dist = 1.0 end
    dx, dy = dx / dist, dy / dist

    if ENTITY.IS_ENTITY_A_PED(e) then
        chaos.throw(e, chaos.vec(dx * 28.0, dy * 28.0, 24.0))
    else
        ENTITY.SET_ENTITY_DYNAMIC(e, true)
        ENTITY.FREEZE_ENTITY_POSITION(e, false)
        if ENTITY.IS_ENTITY_A_VEHICLE(e) then
            VEHICLE.SET_VEHICLE_HANDBRAKE(e, false)
        end
        ENTITY.SET_ENTITY_VELOCITY(e, chaos.vec(dx * 38.0, dy * 38.0, 26.0))
    end
end

local function findAimedTarget(hitPos, me, mine, peds, vehs)
    local best, bestDist = nil, 999.0

    for _, p in ipairs(peds) do
        if p ~= me and p:exists() then
            local pc = chaos.coords(p)
            local d = math.sqrt((pc.x - hitPos.x)^2 + (pc.y - hitPos.y)^2 + (pc.z - hitPos.z)^2)
            if 1.5 > d and bestDist > d then
                best, bestDist = p, d
            end
        end
    end

    for _, v in ipairs(vehs) do
        if v ~= mine and v:exists() then
            local vc = chaos.coords(v)
            local d = math.sqrt((vc.x - hitPos.x)^2 + (vc.y - hitPos.y)^2 + (vc.z - hitPos.z)^2)
            if 2.8 > d and bestDist > d then
                best, bestDist = v, d
            end
        end
    end

    return best
end

chaos.effect{
    name = "Gravity Gun",
    category = "Player",
    type = "short",
    desc = "Any person or vehicle you shoot—even at extreme sniper range—gets blasted into the sky.",
    start = function()
        lastShot = 0
    end,
    tick = function()
        local me = chaos.player()
        if not me:exists() then return end

        local myPos = chaos.coords(me)
        local mine = chaos.vehicle()
        -- Use wide world scans (600 m) instead of short-range nearby scans
        local peds = chaos.pedsWide(SCAN_RADIUS, 120)
        local vehs = chaos.vehiclesWide(SCAN_RADIUS, 120)

        -- Ignore fists, kicks, and melee weapons completely
        if not hasGunEquipped(me) or PED.IS_PED_IN_MELEE_COMBAT(me) then
            for _, p in ipairs(peds) do
                if p ~= me and p:exists() and ENTITY.HAS_ENTITY_BEEN_DAMAGED_BY_ENTITY(p, me, true, false) then
                    ENTITY.CLEAR_ENTITY_LAST_DAMAGE_ENTITY(p)
                end
            end
            for _, v in ipairs(vehs) do
                if v ~= mine and v:exists() and ENTITY.HAS_ENTITY_BEEN_DAMAGED_BY_ENTITY(v, me, true, false) then
                    ENTITY.CLEAR_ENTITY_LAST_DAMAGE_ENTITY(v)
                end
            end
            return
        end

        -- 1. Direct bullet-hit check across the full 600 m scan radius
        for _, p in ipairs(peds) do
            if p ~= me and p:exists() and ENTITY.HAS_ENTITY_BEEN_DAMAGED_BY_ENTITY(p, me, true, false) then
                ENTITY.CLEAR_ENTITY_LAST_DAMAGE_ENTITY(p)
                launchTarget(p, myPos)
                return
            end
        end

        for _, v in ipairs(vehs) do
            if v ~= mine and v:exists() and ENTITY.HAS_ENTITY_BEEN_DAMAGED_BY_ENTITY(v, me, true, false) then
                ENTITY.CLEAR_ENTITY_LAST_DAMAGE_ENTITY(v)
                launchTarget(v, myPos)
                return
            end
        end

        -- 2. Long-range 1,000 m crosshair raycast when firing a gun
        local firing = PED.IS_PED_SHOOTING(me)
            or PAD.IS_CONTROL_PRESSED(0, INPUT_ATTACK)
            or PAD.IS_CONTROL_PRESSED(0, INPUT_VEH_ATTACK)

        if firing and (chaos.now() - lastShot >= 0.08) then
            lastShot = chaos.now()
            local camPos = CAM.GET_FINAL_RENDERED_CAM_COORD()
            local dir = camForward()
            local endPos = chaos.vec(
                camPos.x + dir.x * MAX_RANGE,
                camPos.y + dir.y * MAX_RANGE,
                camPos.z + dir.z * MAX_RANGE
            )
            local hit, hitPos = chaos.probe(camPos, endPos, mine or me)
            if hit and hitPos then
                local target = findAimedTarget(hitPos, me, mine, peds, vehs)
                if target then
                    launchTarget(target, myPos)
                end
            end
        end
    end,
}
