-- Preloads and spawns an indestructible Sprunk vending machine (prop_am_vending_soda_02a) 20 meters ahead of the player.
local SPRUNK_MACHINE_MODEL = "prop_am_vending_soda_02a"
local SPRUNK_HASH = chaos.joaat(SPRUNK_MACHINE_MODEL)

-- Preload model into memory at script load so spawning is instant
STREAMING.REQUEST_MODEL(SPRUNK_HASH, false)

chaos.effect{
    name = "Quick Sprunk Stop",
    category = "World",
    type = "instant",
    desc = "An unbreakable, immovable Sprunk vending machine spawns 20 meters ahead of you.",
    start = function()
        local me = chaos.player()
        if not me:exists() then return end

        local who = chaos.mover()
        local frontPos = ENTITY.GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(who, chaos.vec(0.0, 20.0, 0.0))
        local gz = chaos.groundZ(chaos.vec(frontPos.x, frontPos.y, frontPos.z + 3.0))
        local z = gz or frontPos.z
        local heading = ENTITY.GET_ENTITY_HEADING(who)

        -- If already streamed in memory, spawn immediately with zero coroutine delay
        if STREAMING.HAS_MODEL_LOADED(SPRUNK_HASH) then
            local obj = chaos.spawnObject(SPRUNK_MACHINE_MODEL, chaos.vec(frontPos.x, frontPos.y, z))
            if obj and obj:exists() then
                ENTITY.SET_ENTITY_HEADING(obj, heading)
                OBJECT.PLACE_OBJECT_ON_GROUND_OR_OBJECT_PROPERLY(obj)
                ENTITY.SET_ENTITY_INVINCIBLE(obj, true)
                ENTITY.SET_ENTITY_CAN_BE_DAMAGED(obj, false)
                ENTITY.SET_ENTITY_PROOFS(obj, true, true, true, true, true, true, true, true)
                ENTITY.FREEZE_ENTITY_POSITION(obj, true)
                chaos.notify("Sprunk vending machine deployed!")
                return
            end
        end

        -- Fallback async spawn if the model wasn't cached yet
        chaos.run(function()
            local obj = chaos.spawnObject(SPRUNK_MACHINE_MODEL, chaos.vec(frontPos.x, frontPos.y, z))
            if not obj or not obj:exists() then
                chaos.notify("Failed to spawn Sprunk vending machine")
                return
            end

            ENTITY.SET_ENTITY_HEADING(obj, heading)
            OBJECT.PLACE_OBJECT_ON_GROUND_OR_OBJECT_PROPERLY(obj)
            ENTITY.SET_ENTITY_INVINCIBLE(obj, true)
            ENTITY.SET_ENTITY_CAN_BE_DAMAGED(obj, false)
            ENTITY.SET_ENTITY_PROOFS(obj, true, true, true, true, true, true, true, true)
            ENTITY.FREEZE_ENTITY_POSITION(obj, true)

            chaos.notify("Sprunk vending machine deployed!")
        end)
    end,
}
