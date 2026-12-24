-- Every bullet fired by you or any nearby NPC explodes on impact while active.
local MAX_RANGE = 250.0
local EXPLOSION_TYPE = 0
local EXPLOSION_SCALE = 1.0
local INPUT_ATTACK = 24
local lastPlayerBoom = 0
local pedCooldown = {}
local shooters = {}
local peds = {}
local vehs = {}
local nextScan = 0

local function camForward()
    local rot = CAM.GET_FINAL_RENDERED_CAM_ROT(2)
    local rx, rz = rot.x, rot.z
    if not (math.abs(rx) <= 6.3 and math.abs(rz) <= 6.3 and (rx ~= 0 or rz ~= 0)) then
        rx, rz = math.rad(rx), math.rad(rz)
    end
    local cosP = math.cos(rx)
    return chaos.vec(-math.sin(rz) * cosP, math.cos(rz) * cosP, math.sin(rx))
end

local function traceShooter(ped, ignoreVeh)
    local gun = WEAPON.GET_CURRENT_PED_WEAPON_ENTITY_INDEX(ped, 0)
    local fromPos, dir
    if gun and gun:exists() then
        fromPos = chaos.coords(gun)
        dir = ENTITY.GET_ENTITY_FORWARD_VECTOR(gun)
    else
        local head = chaos.coords(ped)
        fromPos = chaos.vec(head.x, head.y, head.z + 0.6)
        dir = ENTITY.GET_ENTITY_FORWARD_VECTOR(ped)
    end
    local endPos = chaos.vec(
        fromPos.x + dir.x * MAX_RANGE,
        fromPos.y + dir.y * MAX_RANGE,
        fromPos.z + dir.z * MAX_RANGE
    )
    local hit, hitPos = chaos.probe(fromPos, endPos, ignoreVeh or ped)
    if hit and hitPos then
        FIRE.ADD_EXPLOSION(hitPos, EXPLOSION_TYPE, EXPLOSION_SCALE, true, false, 0.35)
        return true
    end
    return false
end

chaos.effect{
    name = "Explosive Bullets",
    category = "World",
    type = "short",
    desc = "Every bullet fired by you or any NPC explodes on impact.",
    start = function()
        lastPlayerBoom = 0
        pedCooldown = {}
        shooters = {}
        peds = {}
        vehs = {}
        nextScan = 0
    end,
    tick = function()
        local me = chaos.player()
        if not me:exists() then return end

        local now = chaos.now()
        local mine = chaos.vehicle()

        -- Refresh nearby peds & vehicles 4 times a second
        if now >= nextScan then
            nextScan = now + 0.25
            peds = chaos.nearbyPeds(120, 35)
            vehs = chaos.nearbyVehicles(120, 20)
            shooters = {me}
            for _, p in ipairs(peds) do
                if p ~= me and p:exists() and WEAPON.IS_PED_ARMED(p, 4) then
                    shooters[#shooters + 1] = p
                end
            end
        end

        -- 1. Player gunfire (camera raycast + weapon muzzle fallback)
        local playerFiring = PED.IS_PED_SHOOTING(me)
            or (WEAPON.IS_PED_ARMED(me, 4) and PAD.IS_CONTROL_PRESSED(0, INPUT_ATTACK))

        if playerFiring and (now - lastPlayerBoom >= 0.08) then
            local camPos = CAM.GET_FINAL_RENDERED_CAM_COORD()
            local dir = camForward()
            local endPos = chaos.vec(
                camPos.x + dir.x * MAX_RANGE,
                camPos.y + dir.y * MAX_RANGE,
                camPos.z + dir.z * MAX_RANGE
            )
            local hit, hitPos = chaos.probe(camPos, endPos, mine or me)
            if hit and hitPos then
                lastPlayerBoom = now
                FIRE.ADD_EXPLOSION(hitPos, EXPLOSION_TYPE, EXPLOSION_SCALE, true, false, 0.35)
            elseif traceShooter(me, mine or me) then
                lastPlayerBoom = now
            end
        end

        -- 2. NPC gunfire (weapon muzzle / forward raycast whenever any armed ped shoots)
        for _, p in ipairs(peds) do
            if p ~= me and p:exists() and PED.IS_PED_SHOOTING(p) then
                local key = tostring(p)
                if now - (pedCooldown[key] or 0) >= 0.12 then
                    pedCooldown[key] = now
                    local pVeh = PED.IS_PED_IN_ANY_VEHICLE(p, false, false, false)
                        and PED.GET_VEHICLE_PED_IS_USING(p, false) or nil
                    traceShooter(p, pVeh or p)
                end
            end
        end

        -- 3. Hit-confirm backup: any ped or vehicle damaged by ANY shooter explodes on contact
        local allTargets = {me}
        for _, p in ipairs(peds) do
            if p ~= me then allTargets[#allTargets + 1] = p end
        end

        for _, target in ipairs(allTargets) do
            if target:exists() then
                for _, attacker in ipairs(shooters) do
                    if attacker ~= target and attacker:exists()
                        and ENTITY.HAS_ENTITY_BEEN_DAMAGED_BY_ENTITY(target, attacker, true, false) then
                        ENTITY.CLEAR_ENTITY_LAST_DAMAGE_ENTITY(target)
                        FIRE.ADD_EXPLOSION(chaos.coords(target), EXPLOSION_TYPE, EXPLOSION_SCALE, true, false, 0.35)
                        break
                    end
                end
            end
        end

        for _, v in ipairs(vehs) do
            if v:exists() then
                for _, attacker in ipairs(shooters) do
                    if attacker:exists() and ENTITY.HAS_ENTITY_BEEN_DAMAGED_BY_ENTITY(v, attacker, true, false) then
                        ENTITY.CLEAR_ENTITY_LAST_DAMAGE_ENTITY(v)
                        FIRE.ADD_EXPLOSION(chaos.coords(v), EXPLOSION_TYPE, EXPLOSION_SCALE, true, false, 0.35)
                        break
                    end
                end
            end
        end
    end,
    stop = function()
        pedCooldown = {}
        shooters = {}
        peds = {}
        vehs = {}
    end,
}
