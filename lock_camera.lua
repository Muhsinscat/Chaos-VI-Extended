-- Switches to a scripted follow camera (which hides the reticle and gameplay HUD) while active.
local cam = nil

chaos.effect{
    name = "Lock Camera",
    category = "Player",
    type = "long",
    desc = "Hides your reticle and gameplay HUD by locking into cinematic follow-cam mode.",
    start = function()
        local me = chaos.player()
        if not me:exists() then return end

        local pos = CAM.GET_GAMEPLAY_CAM_COORD()
        local rot = CAM.GET_GAMEPLAY_CAM_ROT(2)
        local fov = CAM.GET_GAMEPLAY_CAM_FOV()

        cam = CAM.CREATE_CAMERA_WITH_PARAMS(chaos.joaat("DEFAULT_SCRIPTED_CAMERA"), pos, rot, fov, true, 2)
        if cam and cam ~= 0 and CAM.DOES_CAM_EXIST(cam) then
            CAM.SET_CAM_ACTIVE(cam, true)
            CAM.RENDER_SCRIPT_CAMS(true, false, 0, true, false, 0)
        end
    end,
    tick = function()
        if not cam or not CAM.DOES_CAM_EXIST(cam) then return end

        local me = chaos.player()
        if not me:exists() then return end

        -- Keep the scripted camera synced behind the player/vehicle so you can still play normally
        local who = chaos.mover()
        local offset = (who ~= me) and chaos.vec(0.0, -6.5, 2.4) or chaos.vec(0.0, -3.2, 1.3)
        local camPos = ENTITY.GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(who, offset)
        local lookAt = ENTITY.GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(who, chaos.vec(0.0, 4.0, 0.8))

        CAM.SET_CAM_COORD(cam, camPos, false)
        CAM.POINT_CAM_AT_COORD(cam, lookAt)
    end,
    stop = function()
        if cam and CAM.DOES_CAM_EXIST(cam) then
            CAM.SET_CAM_ACTIVE(cam, false)
            CAM.DESTROY_CAM(cam, false)
        end
        cam = nil
        CAM.RENDER_SCRIPT_CAMS(false, false, 0, true, false, 0)
    end,
}
