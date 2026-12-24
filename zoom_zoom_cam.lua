-- Port of GTA V Chaos Mod's "Zoom Zoom Cam" with a slower zoom cycle:
-- Smoothly zooms the camera FOV in and out between wide-angle (115°) and telephoto (18°).
local MIN_FOV = 18.0
local MAX_FOV = 115.0
local ZOOM_SPEED = 2.4

local cam = nil
local elapsed = 0.0

chaos.effect{
    name = "Zoom Zoom Cam",
    category = "Camera",
    type = "short",
    desc = "Smoothly zooms your camera FOV in and out nonstop!",
    start = function()
        elapsed = 0.0
        local pos = CAM.GET_GAMEPLAY_CAM_COORD()
        local rot = CAM.GET_GAMEPLAY_CAM_ROT(2)

        cam = CAM.CREATE_CAMERA_WITH_PARAMS(
            chaos.joaat("DEFAULT_SCRIPTED_CAMERA"),
            pos, rot, 60.0, true, 2
        )
        if cam and cam ~= 0 and CAM.DOES_CAM_EXIST(cam) then
            CAM.SET_CAM_ACTIVE(cam, true)
            CAM.RENDER_SCRIPT_CAMS(true, false, 0, true, false, 0)
        end
    end,
    tick = function(dt)
        if not cam or not CAM.DOES_CAM_EXIST(cam) then return end
        local me = chaos.player()
        if not me:exists() then return end

        local step = dt or 0.016
        elapsed = elapsed + step

        local who = chaos.mover()
        local offset = (who ~= me) and chaos.vec(0.0, -6.5, 2.1) or chaos.vec(0.0, -3.5, 1.05)
        local lookOffset = (who ~= me) and chaos.vec(0.0, 4.0, 1.0) or chaos.vec(0.0, 3.0, 0.65)

        local camPos = ENTITY.GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(who, offset)
        local lookAt = ENTITY.GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(who, lookOffset)

        local mid = (MAX_FOV + MIN_FOV) * 0.5
        local amp = (MAX_FOV - MIN_FOV) * 0.5
        local fov = mid + math.sin(elapsed * ZOOM_SPEED) * amp

        CAM.SET_CAM_COORD(cam, camPos, false)
        CAM.POINT_CAM_AT_COORD(cam, lookAt)
        CAM.SET_CAM_FOV(cam, fov)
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
