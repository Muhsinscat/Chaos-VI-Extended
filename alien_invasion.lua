-- Continuously spawns css_ufoara_m_00 spread out around you at a steady pace armed with the Coil Shocker (0xF591E1D5),
-- and deletes every single one via chaos.remove() when the effect ends.
local ALIEN_MODEL = "css_ufoara_m_00"
local ALIEN_HASH = chaos.joaat(ALIEN_MODEL)
local COIL_SHOCKER_HASH = 0xF591E1D5
local KLOSE_K17_HASH = 0x5875B5DC
local MAX_SIMULTANEOUS_ALIENS = 25
local SPAWN_INTERVAL_SEC = 3.2

local active = false
local aliens = {}
local allSpawned = {}
local nextSpawn = 0
local nextCombatRefresh = 0

local function armAndForceCombat(alien, me)
    if not alien or not alien:exists() or not me or not me:exists() then return end

    local held = WEAPON._GET_PED_CURRENT_HELD_WEAPON(alien)
    if held ~= COIL_SHOCKER_HASH and held ~= KLOSE_K17_HASH then
        if chaos.giveWeapon(alien, COIL_SHOCKER_HASH) then
            WEAPON.SET_CURRENT_PED_WEAPON(alien, COIL_SHOCKER_HASH, true, 0, false, false, 0)
        end
        held = WEAPON._GET_PED_CURRENT_HELD_WEAPON(alien)
        if held ~= COIL_SHOCKER_HASH then
            chaos.giveWeapon(alien, KLOSE_K17_HASH)
            WEAPON.SET_CURRENT_PED_WEAPON(alien, KLOSE_K17_HASH, true, 0, false, false, 0)
            held = KLOSE_K17_HASH
        end
    end

    local ammoType = WEAPON.GET_PED_AMMO_TYPE_FROM_WEAPON(alien, held)
    if ammoType and ammoType ~= 0 then
        WEAPON.SET_PED_AMMO_BY_TYPE(alien, ammoType, 999, chaos.joaat("ADD_REASON_DEFAULT"))
    end
    WEAPON.SET_PED_INFINITE_AMMO_CLIP(alien, true)
    WEAPON._REFILL_AMMO_IN_CURRENT_PED_WEAPON(alien)
    WEAPON.SET_ALLOW_ANY_WEAPON_DROP(alien, false)

    PED.SET_PED_RELATIONSHIP_GROUP_HASH(alien, chaos.joaat("HATES_PLAYER"))
    PED.SET_BLOCKING_OF_NON_TEMPORARY_EVENTS(alien, true)
    PED.SET_PED_KEEP_TASK(alien, true)
    PED.SET_PED_COMBAT_ABILITY(alien, 2)
    PED.SET_PED_COMBAT_MOVEMENT(alien, 2)
    PED.SET_PED_COMBAT_RANGE(alien, 0)
    PED.SET_PED_ACCURACY(alien, 90)
    PED.SET_PED_SHOOT_RATE(alien, 100)
    PED.SET_PED_FIRING_PATTERN(alien, chaos.joaat("FIRING_PATTERN_FULL_AUTO"))

    for _, id in ipairs({7, 16, 17, 23, 43}) do
        PED.SET_PED_COMBAT_ATTRIBUTES(alien, id, true)
    end
    for _, id in ipairs({8, 15, 64, 65}) do
        PED.SET_PED_COMBAT_ATTRIBUTES(alien, id, false)
    end

    PED.REGISTER_TARGET(alien, me, true)
    TASK.TASK_COMBAT_PED(alien, me, 0, 0, 0, 0)
end

chaos.effect{
    name = "Alien Invasion",
    category = "Peds",
    type = "short",
    desc = "Aliens are taking over our world!",
    start = function()
        active = true
        aliens = {}
        allSpawned = {}
        nextSpawn = 0
        nextCombatRefresh = 0
    end,
    tick = function()
        if not active then return end
        local me = chaos.player()
        if not me:exists() then return end

        local now = chaos.now()

        -- Continuously spawn a new alien every 3.2 seconds throughout the entire effect
        if now >= nextSpawn then
            nextSpawn = now + SPAWN_INTERVAL_SEC

            for i = #aliens, 1, -1 do
                local a = aliens[i]
                if not a or not a:exists() or PED.IS_PED_DEAD_OR_DYING(a, true) then
                    table.remove(aliens, i)
                end
            end

            if MAX_SIMULTANEOUS_ALIENS > #aliens then
                local pos = chaos.coords(me)
                local angle = math.random() * 2.0 * math.pi
                local dist = 10.0 + math.random() * 12.0
                local x = pos.x + math.cos(angle) * dist
                local y = pos.y + math.sin(angle) * dist
                local gz = chaos.groundZ(chaos.vec(x, y, pos.z + 5.0))
                local z = gz and (gz + 1.0) or pos.z
                local heading = (math.deg(angle) + 180.0) % 360.0

                chaos.run(function()
                    local alien = chaos.spawnPed(ALIEN_MODEL, chaos.vec(x, y, z), heading)
                    if not alien or not alien:exists() then return end

                    if not active then
                        chaos.remove(alien)
                        return
                    end

                    aliens[#aliens + 1] = alien
                    allSpawned[#allSpawned + 1] = alien

                    PED.SET_PED_MAX_HEALTH(alien, 250)
                    ENTITY.SET_ENTITY_HEALTH(alien, 250, nil, false, false)

                    TASK.CLEAR_PED_TASKS_IMMEDIATELY(alien, false, false)
                    chaos.wait(0)

                    if not active then
                        if alien:exists() then
                            chaos.remove(alien)
                        end
                        return
                    end

                    local p = chaos.player()
                    if p:exists() then
                        armAndForceCombat(alien, p)
                    end
                end)
            end
        end

        if now >= nextCombatRefresh then
            nextCombatRefresh = now + 0.6
            for _, a in ipairs(aliens) do
                if a and a:exists() and not PED.IS_PED_DEAD_OR_DYING(a, true) then
                    if not PED.IS_PED_IN_COMBAT(a, me) then
                        armAndForceCombat(a, me)
                    else
                        WEAPON._REFILL_AMMO_IN_CURRENT_PED_WEAPON(a)
                    end
                end
            end
        end
    end,
    stop = function()
        active = false

        for _, a in ipairs(allSpawned) do
            if a and a:exists() then
                chaos.remove(a)
            end
        end

        local me = chaos.player()
        for _, p in ipairs(chaos.nearbyPeds(250, 100)) do
            if p ~= me and p:exists() and ENTITY.GET_ENTITY_MODEL(p) == ALIEN_HASH then
                chaos.remove(p)
            end
        end

        aliens = {}
        allSpawned = {}
    end,
}
