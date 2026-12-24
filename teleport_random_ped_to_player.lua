-- Instant effect: picks a random living ped in the area and teleports them right in front of you.
chaos.effect{
    name = "Teleport Random Ped to Player",
    category = "Peds",
    type = "instant",
    desc = "Warps a random nearby pedestrian right in front of you.",
    start = function()
        local me = chaos.player()
        if not me:exists() then return end

        local candidates = {}
        for _, p in ipairs(chaos.pedsWide(200, 60)) do
            if p and p:exists() and p ~= me and not PED.IS_PED_A_PLAYER(p)
                and not PED.IS_PED_DEAD_OR_DYING(p, true) then
                candidates[#candidates + 1] = p
            end
        end

        if #candidates == 0 then
            chaos.notify("No nearby peds found!")
            return
        end

        local target = candidates[math.random(#candidates)]
        local who = chaos.mover()
        local spawnPos = ENTITY.GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(who, chaos.vec(0.0, 2.5, 0.0))
        local gz = chaos.groundZ(chaos.vec(spawnPos.x, spawnPos.y, spawnPos.z + 4.0))
        local z = gz and (gz + 1.0) or spawnPos.z
        local faceHeading = (ENTITY.GET_ENTITY_HEADING(who) + 180.0) % 360.0

        TASK.CLEAR_PED_TASKS_IMMEDIATELY(target, false, false)
        ENTITY.SET_ENTITY_COORDS_NO_OFFSET(target, chaos.vec(spawnPos.x, spawnPos.y, z), false, false, false, -1.0)
        ENTITY.SET_ENTITY_HEADING(target, faceHeading)
    end,
}
