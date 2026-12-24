-- Kills the player once if they consume either Zombix (0x2D06662E) or Adrenaline (0x11B52F05) while active.
local ITEMS = {
    { hash = 0x2D06662E, name = "Zombix" },
    { hash = 0x11B52F05, name = "Adrenaline" },
}

local lastCounts = {}
local nextCheck = 0
local triggered = false

local function syncCounts(me)
    local invId = INVENTORY._INVENTORY_GET_INVENTORY_ID_FROM_PED(me)
    if invId and invId ~= 0 then
        for _, item in ipairs(ITEMS) do
            lastCounts[item.hash] = INVENTORY._INVENTORY_GET_INVENTORY_ITEM_COUNT_WITH_ITEMID(invId, item.hash, false)
        end
    end
end

local function killPlayerOnce(me, itemName)
    if triggered then return end
    triggered = true

    if chaos.godMode() then
        chaos.godMode(false)
    end
    ENTITY.SET_ENTITY_INVINCIBLE(me, false)
    ENTITY.SET_ENTITY_HEALTH(me, 0, nil, false, false)
    chaos.notify("Lethal " .. itemName .. " overdose!")
end

chaos.effect{
    name = "Zombix Overdose",
    category = "Player",
    type = "long",
    desc = "Taking either Zombix or Adrenaline while active is instantly fatal.",
    start = function()
        lastCounts = {}
        nextCheck = 0
        triggered = false
        local me = chaos.player()
        if me:exists() then
            syncCounts(me)
        end
    end,
    tick = function()
        local me = chaos.player()
        if not me:exists() then return end

        -- While dead/respawning, keep inventory counts synced and wait until alive again
        if PED.IS_PED_DEAD_OR_DYING(me, true) or PLAYER.IS_PLAYER_DEAD(PLAYER.GET_PLAYER_INDEX()) then
            syncCounts(me)
            return
        end

        -- Re-arm cleanly once respawned and no item interaction is running
        if triggered then
            if not TASK.IS_PED_RUNNING_TASK_ITEM_INTERACTION(me, false) then
                triggered = false
                syncCounts(me)
            end
            return
        end

        -- 1. Instant detection via active item-consumption interaction
        if TASK.IS_PED_RUNNING_TASK_ITEM_INTERACTION(me, false) then
            local activeItem = TASK.GET_ITEM_INTERACTION_ITEM_ID(me, false)
            for _, item in ipairs(ITEMS) do
                if activeItem == item.hash then
                    local prev = lastCounts[item.hash]
                    if prev and prev > 0 then
                        lastCounts[item.hash] = prev - 1
                    end
                    killPlayerOnce(me, item.name)
                    return
                end
            end
        end

        -- 2. Backup detection via inventory count drop every 0.25 s
        local now = chaos.now()
        if now >= nextCheck then
            nextCheck = now + 0.25
            local invId = INVENTORY._INVENTORY_GET_INVENTORY_ID_FROM_PED(me)
            if invId and invId ~= 0 then
                for _, item in ipairs(ITEMS) do
                    local curCount = INVENTORY._INVENTORY_GET_INVENTORY_ITEM_COUNT_WITH_ITEMID(invId, item.hash, false)
                    local prevCount = lastCounts[item.hash]
                    if prevCount and prevCount > curCount then
                        lastCounts[item.hash] = curCount
                        killPlayerOnce(me, item.name)
                        return
                    end
                    lastCounts[item.hash] = curCount
                end
            end
        end
    end,
    stop = function()
        lastCounts = {}
        triggered = false
    end,
}
