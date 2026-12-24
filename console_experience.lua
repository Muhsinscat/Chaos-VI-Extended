-- Forces world buildings, roads, and entities into low-poly SLOD meshes & blurry textures,
-- and caps the game frame rate to ~15 FPS (66.7 ms per frame).
local TARGET_FPS = 15.0
local TARGET_FRAME_SEC = 1.0 / TARGET_FPS

local active = false
local nextLodScan = 0
local collisionRefreshTick = 0

chaos.effect{
    name = "Console Experience",
    category = "World",
    type = "short",
    desc = "Experience GTA VI how it was originally intended to be played..",
    start = function()
        active = true
        nextLodScan = 0
        collisionRefreshTick = 0
        STREAMING.CLEAR_HD_AREA()

        local who = chaos.mover()
        if who and who:exists() then
            ENTITY.SET_ENTITY_SHOULD_FREEZE_WAITING_ON_COLLISION(who, false)
        end

        -- Frame-rate limiter coroutine using chaos.wait() (safe from the 250ms Lua spin-loop timeout)
        chaos.run(function()
            local lastFrameTime = chaos.now()
            while active do
                local now = chaos.now()
                local elapsed = now - lastFrameTime
                local sleepSec = TARGET_FRAME_SEC - elapsed
                if sleepSec > 0.002 then
                    chaos.wait(math.floor(sleepSec * 1000.0))
                else
                    chaos.wait(1)
                end
                lastFrameTime = chaos.now()
            end
        end)
    end,
    tick = function()
        local me = chaos.player()
        if not me:exists() then return end

        local who = chaos.mover()
        if who and who:exists() then
            ENTITY.SET_ENTITY_SHOULD_FREEZE_WAITING_ON_COLLISION(who, false)
        end

        STREAMING.CLEAR_HD_AREA()

        -- Pulse streaming focus 650m away to force buildings/roads into low-poly SLOD meshes,
        -- while briefly returning focus every 15 frames (or if collision drops) so ground collision stays solid
        collisionRefreshTick = (collisionRefreshTick + 1) % 15
        if collisionRefreshTick == 0 or not ENTITY.HAS_COLLISION_LOADED_AROUND_ENTITY(who) then
            STREAMING.CLEAR_FOCUS()
            local pos = chaos.coords(who)
            STREAMING.REQUEST_COLLISION_AT_COORD(pos)
        else
            local pos = chaos.coords(who)
            STREAMING.SET_FOCUS_POS_AND_VEL(
                chaos.vec(pos.x + 650.0, pos.y + 650.0, pos.z + 120.0),
                chaos.vec(0.0, 0.0, 0.0)
            )
        end

        -- Force all nearby vehicles, peds, and props to 1-meter LOD distance
        local now = chaos.now()
        if now >= nextLodScan then
            nextLodScan = now + 0.35

            local myVeh = chaos.vehicle()
            if myVeh and myVeh:exists() then
                ENTITY.SET_ENTITY_LOD_DIST(myVeh, 1)
                VEHICLE.SET_VEHICLE_LOD_MULTIPLIER(myVeh, 0.001)
            end

            for _, v in ipairs(chaos.vehiclesWide(200, 60)) do
                if v:exists() then
                    ENTITY.SET_ENTITY_LOD_DIST(v, 1)
                    VEHICLE.SET_VEHICLE_LOD_MULTIPLIER(v, 0.001)
                end
            end

            for _, p in ipairs(chaos.pedsWide(200, 60)) do
                if p ~= me and p:exists() then
                    ENTITY.SET_ENTITY_LOD_DIST(p, 1)
                end
            end

            for _, obj in ipairs(chaos.objects(120, 60)) do
                if obj:exists() then
                    ENTITY.SET_ENTITY_LOD_DIST(obj, 1)
                end
            end
        end
    end,
    stop = function()
        active = false
        STREAMING.CLEAR_FOCUS()

        local me = chaos.player()
        local myVeh = chaos.vehicle()
        if myVeh and myVeh:exists() then
            ENTITY.SET_ENTITY_LOD_DIST(myVeh, 500)
            VEHICLE.SET_VEHICLE_LOD_MULTIPLIER(myVeh, 1.0)
        end

        for _, v in ipairs(chaos.vehiclesWide(250, 60)) do
            if v:exists() then
                ENTITY.SET_ENTITY_LOD_DIST(v, 500)
                VEHICLE.SET_VEHICLE_LOD_MULTIPLIER(v, 1.0)
            end
        end
        for _, p in ipairs(chaos.pedsWide(250, 60)) do
            if p ~= me and p:exists() then
                ENTITY.SET_ENTITY_LOD_DIST(p, 500)
            end
        end
        for _, obj in ipairs(chaos.objects(150, 60)) do
            if obj:exists() then
                ENTITY.SET_ENTITY_LOD_DIST(obj, 500)
            end
        end
    end,
}
