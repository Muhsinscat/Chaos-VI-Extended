-- Spawns the tiger (0xE7F7F58DC54686D9) slightly to the right of the player and sets it to attack.
local TIGER_HASH = 0xE7F7F58DC54686D9

chaos.effect{
    name = "Spawn Tiger",
    category = "Peds",
    type = "instant",
    desc = "Spawns a tiger right beside you!",
    start = function()
        local me = chaos.player()
        if not me:exists() then return end

        chaos.run(function()
            local spawnPos = ENTITY.GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(me, chaos.vec(1.8, 0.0, 0.0))
            local heading = ENTITY.GET_ENTITY_HEADING(me)

            local tiger = chaos.spawnPed(TIGER_HASH, spawnPos, heading)
            if tiger and tiger:exists() then
                PED.SET_BLOCKING_OF_NON_TEMPORARY_EVENTS(tiger, true)
                PED.REGISTER_TARGET(tiger, me, true)
                TASK.TASK_COMBAT_PED(tiger, me, 0, 0, 0, 0)
            else
                chaos.log(string.format("Surprise Tiger: hash 0x%X failed to spawn", TIGER_HASH))
            end
        end)
    end,
}
