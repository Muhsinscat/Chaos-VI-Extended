-- Drains the player's stamina rapidly to 0 and makes them drunk if they don't take Zombix (0x2D06662E) every 15 seconds.
local ZOMBIX_HASH = 0x2D06662E
local DOSE_INTERVAL_SEC = 15.0
local DRAIN_RATE_PER_SEC = 45.0

local deadline = 0
local lastCount = -1
local nextInvCheck = 0
local inWithdrawal = false
local warned = false

local function getZombixCount(me)
    local invId = INVENTORY._INVENTORY_GET_INVENTORY_ID_FROM_PED(me)
    if invId and invId ~= 0 then
        return INVENTORY._INVENTORY_GET_INVENTORY_ITEM_COUNT_WITH_ITEMID(invId, ZOMBIX_HASH, false)
    end
    return -1
end

local function clearWithdrawalEffects(me)
    inWithdrawal = false
    warned = false
    CAM.STOP_GAMEPLAY_CAM_SHAKING(true)
    if me and me:exists() then
        PED._SET_PED_DRUNKNESS(me, false, 0.0)
        PED._SET_STAMINA_RECHARGE_MULTIPLIER(me, 1.0)
    end
end

local function resetTimer(me)
    deadline = chaos.now() + DOSE_INTERVAL_SEC
    clearWithdrawalEffects(me)
    if me and me:exists() then
        PED._RESTORE_PED_STAMINA(me, 100.0)
    end
    chaos.notify("Zombix dose taken — 15s until withdrawal!")
end

chaos.effect{
    name = "Zombix Withdrawal",
    category = "Player",
    type = "long",
    desc = "Take Zombix every 15 seconds or your stamina drains to 0 and you get hit with a heavy drunk wobble.",
    start = function()
        local me = chaos.player()
        deadline = chaos.now() + DOSE_INTERVAL_SEC
        inWithdrawal = false
        warned = false
        nextInvCheck = 0
        lastCount = me:exists() and getZombixCount(me) or -1
        chaos.notify("Zombix Withdrawal: take Zombix within 15 seconds!")
    end,
    tick = function(dt)
        local me = chaos.player()
        if not me:exists() then return end

        local step = dt or 0.016
        local now = chaos.now()

        -- Reset timer and clear withdrawal effects if the player dies/respawns
        if PED.IS_PED_DEAD_OR_DYING(me, true) or PLAYER.IS_PLAYER_DEAD(PLAYER.GET_PLAYER_INDEX()) then
            deadline = now + DOSE_INTERVAL_SEC
            lastCount = getZombixCount(me)
            clearWithdrawalEffects(me)
            return
        end

        -- 1. Instant detection if player starts taking Zombix via item interaction
        if TASK.IS_PED_RUNNING_TASK_ITEM_INTERACTION(me, false) then
            if TASK.GET_ITEM_INTERACTION_ITEM_ID(me, false) == ZOMBIX_HASH then
                local cur = getZombixCount(me)
                if cur >= 0 then
                    lastCount = math.max(0, cur - 1)
                end
                resetTimer(me)
                return
            end
        end

        -- 2. Backup detection every 0.25 s if Zombix inventory count drops
        if now >= nextInvCheck then
            nextInvCheck = now + 0.25
            local curCount = getZombixCount(me)
            if lastCount >= 0 and curCount >= 0 and lastCount > curCount then
                lastCount = curCount
                resetTimer(me)
                return
            end
            if curCount >= 0 then
                lastCount = curCount
            end
        end

        -- 3. Check 15-second withdrawal deadline
        local remaining = deadline - now
        if remaining > 0 then
            if 3.0 >= remaining and not warned then
                warned = true
                chaos.notify("3 seconds left — take Zombix!")
            end
        else
            -- Past 15 seconds without a dose: drain stamina to 0 AND apply the drunk effect
            if not inWithdrawal then
                inWithdrawal = true
                CAM.SHAKE_GAMEPLAY_CAM(chaos.joaat("DRUNK_SHAKE"), 1.35)
            end

            PED._SET_STAMINA_RECHARGE_MULTIPLIER(me, 0.0)
            PED._CHANGE_PED_STAMINA(me, -(DRAIN_RATE_PER_SEC * step))
            PED._SET_PED_DRUNKNESS(me, true, 1.0)
            if not CAM.IS_GAMEPLAY_CAM_SHAKING() then
                CAM.SHAKE_GAMEPLAY_CAM(chaos.joaat("DRUNK_SHAKE"), 1.35)
            end
        end
    end,
    stop = function()
        local me = chaos.player()
        clearWithdrawalEffects(me)
    end,
}
